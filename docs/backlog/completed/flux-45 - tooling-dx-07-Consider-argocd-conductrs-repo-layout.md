---
id: FLUX-45
title: 'tooling-dx 07: Consider argocd-conductr''s repo layout'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.192Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 45000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Consider moving to the layout `argocd-conductr` uses and `ka0s`, the chaos
sibling, has adopted (its user decided to keep it there):

- `envs/<env>/` is bootstrap only: Flux `Kustomization` CRs, one per
  component, ordered with `dependsOn`.
- `apps/infra/<component>/` and `apps/apps/<app>/`: one directory per
  component, no `base` / `lib` / `common` / `local` tiers.
- A component gets an `envs/<class>/` overlay only when it really differs per
  cluster.

It would replace `clusters/` + `infrastructure/{lib,common,local}/{controllers,configs}`
+ `apps/{base,local}` and the two-phase `infra-controllers` → `infra-configs`
split.

### Why it might be worth it

- Two of the three siblings would share one layout, so moving between them is
  cheaper for people and agents.
- One `Kustomization` per component contains a failure: one
  `ImagePullBackOff` keeps only its own `Kustomization` not Ready, instead of
  all of `infra-controllers` and everything that depends on it. The Baseline
  check and Gitea's commit statuses (observability 07) would name the broken
  component.
- `dependsOn` per component says why something waits, where the two-phase
  split says only "controllers before configs".

ADR 0001 does not require the same layout ("close" means a shared language,
the same Baseline check in shape, Shared Components at the same versions, not
shared code). So this is a "consider", not a mandate.

### What a move touches here

- OpenTofu reads bootstrap files by path (`tf/main.tf`): cilium's release
  and source, Gitea's release and source, `clusters/local/flux-system/`
  (Flux Operator and `FluxInstance`, whose `sync.path` is `clusters/local`).
- `.sourceignore`, `tools/validate.sh`, `make set-gitops-rev` /
  `set-gitops-repo`, image automation's paths, `AGENTS.md`, `README.md`,
  `tf/README.md`, and the commented Trials in each `kustomization.yaml`.
- Per-component `Kustomization`s each need the SOPS decryption and
  `postBuild` settings the three current ones share.
- Proof: `make cluster-up` from scratch and `make test` before and after,
  and a broken component holding only its own `Kustomization`.

### Related

- tooling-dx 02 naming (FLUX-40): the `infra-controllers` /
  `infra-configs` names go away with the split.
- tooling-dx 04 DRY (FLUX-42): one directory per component removes the
  tiers that duplicate settings today; 04 may close with this.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-21 — Filed at the request of the argocd-conductr / flux-conductr
alignment session (from the ka0s layout decision). File only, nothing
implemented.
2026-12-22 — Done on branch `layout`. `envs/local/` holds `flux-system/`,
`infrastructure.yaml` (9 `infra-*` Kustomizations) and `apps.yaml`
(`apps-acme`, `apps-flux-system`); `envs/local/kustomization.yaml` patches in
what they share (source, prune, SOPS, `postBuild`). Components moved to
`apps/infra/<component>/` (off ones too), apps to `apps/apps/<app>/`.
Proven with a full rebuild (no in-place migration): `make cluster-up` then
`make test` passed (120s). The rebuild caught two things: `make
set-gitops-repo` still searched `clusters infrastructure`, so Gitea's copy
kept GitHub's URL and Flux moved to GitHub (fixed); and metrics-server needs
the `monitoring` namespace from observability (now `dependsOn` it). Image
automation, checked through Git: a throwaway 7.0.0 pin on Gitea was bumped
to 7.1.0 in `apps/apps/acme/release-podinfo.yaml`. Isolation, checked through
Git: an invalid ConfigMap in `apps/infra/flagger` turned only `infra-flagger`
and its dependants (`apps-acme`, `apps-flux-system`) not Ready; the other
nine stayed Ready, and restoring recovered all.

---
<!-- COMMENTS:END -->
