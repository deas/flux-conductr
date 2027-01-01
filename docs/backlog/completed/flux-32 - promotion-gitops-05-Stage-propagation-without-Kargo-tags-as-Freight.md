---
id: FLUX-32
title: 'promotion-gitops 05: Stage propagation without Kargo: tags as Freight'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.210Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 32000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
  - at: '2027-01-01T12:30:56Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial

`argocd-conductr` moves changes between stages with Kargo (its ADR 0001,
`docs/kargo-promotion.md`): a `wip` commit becomes Freight, flows into `test`
automatically and into `prod` only by a manual Promotion of Freight verified
in `test`; Kargo renders to machine-owned branches (`rendered`,
`stage/cluster-*`) that Argo CD reads; the control plane always tracks `wip`.
Kargo is not a native fit for Flux. This is the Flux-native way to the same
scenario: **one team fully owns both stages**, so no cross-team RBAC or
hand-off is needed - only a record of what runs in prod, a gate, and evidence
that it was healthy in test.

### Approach (A, try first)

- **test:** a Flux `Kustomization` on the Tracked Branch, path
  `apps/<app>/stages/test`; every commit lands.
- **Promote:** an immutable git tag (e.g. `orders/v1.4.0`) on a commit test
  ran. A small `tools/promote` tags and pushes only after checking that the
  test `Kustomization` is Ready at that revision and its Flagger `Canary`
  succeeded (the "verified upstream" gate); a human running it is the manual
  gate. `flux diff kustomization` against prod shows what it would change.
- **prod:** a `GitRepository` following the app's tags (`spec.ref.semver`),
  `Kustomization` on `stages/prod`; or a Flux Operator
  `ResourceSetInputProvider` (`GiteaTag`/`GitHubTag`, semver filter,
  `schedule` with cron + window for deploy windows) feeding a `ResourceSet`.
- **Rollback:** point prod at the previous tag.
- **Between clusters** (the sibling's whole-env pipeline): each cluster's own
  Flux pulls; the prod cluster's `apps` read a tag, while its `FluxInstance`
  and infrastructure keep tracking the Tracked Branch - the control plane is
  never promoted.
- **Terms:** Stage = a `stages/<stage>` folder plus a tag prefix; Freight = a
  tagged commit; Promotion = pushing the tag; Gate = the tag ref (no
  `stage/*` branches). That departs from the sibling on purpose: write an ADR
  when this is decided.

### Considered, not first

- **B, OCI artifacts as Freight** (closest to Rendered Configs): see 06.
- **Kargo anyway:** its git steps are agent-agnostic, but as far as known it
  has no Flux health step like `argocd-update`; we would pay for Kargo and
  still write verification. Only for exact parity with the sibling.
- **Flux's "promote with GitHub Actions":** an `Alert` on test's upgrade
  triggers CI that opens a PR bumping prod; needs CI on the Git Server
  (Gitea Actions + a runner), heavy for kind.

### Verify first

Nothing here has been run. The Flux Operator 0.65.0 CRDs on the cluster list
`GiteaTag`, `GitHubTag`, `OCIArtifactTag`, provider `schedule` (cron, window)
and `ResourceSet.spec.steps`; check that `GiteaTag` works against the
in-cluster Gitea over plain http with its login.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A sample app (podinfo, or a port of the sibling's `orders`) runs as `<app>-test` and `<app>-prod` namespaces on the local cluster.
- [x] #2 A commit reaches test only; `tools/promote` refuses an unverified revision and promotes a verified one; prod then runs it.
- [x] #3 Rollback to the previous tag works.
- [x] #4 It comes up with every cold rebuild and `make test` passes; with it removed the cluster still reaches the Baseline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Filed from a design discussion, open for a human to triage.
2026-12-21 — Triage: ready-for-agent — the design stands as written; start with the `GiteaTag` provider check.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. Acceptance rewritten: on with every rebuild, not off on a fresh clone.
2026-12-22 — Built (`apps/apps/podinfo`, `tools/promote`, `tools/gitea tags|tag`):
- The `GiteaTag` provider reads the in-cluster Gitea over plain http with no
  token (the repo is public). A tag prefix (`podinfo/v1.0.0`) does not parse
  as semver in the provider, so a release tag is `v<semver>+<app>`: the build
  metadata names the app, `includeTag` picks it, `semver` orders it.
- The gate is the test Kustomization (`wait: true`) Ready at the revision,
  read from its `lastAppliedRevision`; tags go on Gitea's commit through its
  API, since `tools/gitops-push` makes Gitea's SHAs differ from local ones.
  No Canary in the stages: the sample stays small; acme keeps Flagger.
- Proven on the running cluster: `tools/promote podinfo 1.0.0 deadbeef` was
  refused; 1.0.0 put "release 1" in prod; a commit with "release 2" reached
  test only; 1.1.0 promoted it; 1.1.1 on 1.0.0's commit rolled prod back to
  "release 1". Each change reached prod within the provider's 1m interval.
- Open: the cold rebuild with `make test`. `make test` on the running cluster
  was cut short when the host's load average went past 300 (other clusters)
  and its control plane lost its leases. Prod is empty after a rebuild until
  the first promotion (Gitea starts with no tags).
- The ADR this asks for waits on a human deciding the approach (06 compares).
2026-12-22 — Done. Cold rebuild (host load back to normal): up in 1.5 min,
`make test` passed (225 s), all Kustomizations Ready, test ran "release 2",
prod empty (no tags yet). Probe `make gitea-push` of a commit removing both
stage Kustomizations: `podinfo-test`, the provider and the ResourceSet were
pruned, `make test` passed (75 s); the revert brought them back, and
`tools/promote podinfo 1.0.0` on the fresh cluster put prod at "release 2".

---
<!-- COMMENTS:END -->
