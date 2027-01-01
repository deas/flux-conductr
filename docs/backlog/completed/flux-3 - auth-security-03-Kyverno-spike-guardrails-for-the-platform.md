---
id: FLUX-3
title: 'auth-security 03: Kyverno spike: guardrails for the platform'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.034Z'
labels: []
milestone: m-0
dependencies: []
documentation:
  - docs/plans/auth-security/spec.md
type: task
ordinal: 3000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
  - at: '2027-01-01T12:30:53Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial (off on a fresh clone; kept for learning and experimentation)

Bring Kyverno back as a working Trial: policies that guard what this
platform actually runs, proven through Git the same way as the Baseline
tickets. Today only the `HelmRepository` source exists
(`apps/infra/sources/kyverno.yaml`, commented in its
`kustomization.yaml`).

### Steps

1. **Check first:** Kyverno chart 3.10.0 (Kyverno v1.20.0, latest stable on
   2026-12-21) beside Cilium on kind; whether podinfo images are signed with
   cosign (keyless, from its GitHub release workflow).
2. **Install:** `apps/infra/kyverno` (HelmRelease, exact pin), its
   source on, with its own Kustomization (`wait: true`) in
   `envs/local/infrastructure.yaml`; policies in `apps/infra/kyverno-policies`
   with a Kustomization that `dependsOn` it (they need the CRDs).
3. **Validate, Audit then Enforce:** pods in `acme` set resource requests and
   no `:latest` tag; images come from an allow-list. Violations show as
   `PolicyReport`s; Kyverno's metrics in Prometheus and one Grafana panel.
4. **Mutate:** default labels and resource requests where missing.
5. **Generate:** a namespace labelled as a tenant gets a default-deny
   `NetworkPolicy` and a `ResourceQuota`, kept in sync.
6. **Flux lock-down** (Flux's multi-tenancy pattern): sources only from the
   in-cluster Gitea; tenant `Kustomization`s run with their own service
   account.
7. **Optional:** `verifyImages` for podinfo, so image automation's bumps
   roll out only when signed (if step 1 finds signatures).
8. **Shift left:** the Kyverno CLI pinned in `.tool-versions`, and
   `make validate` runs the policies against the rendered manifests.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Turned on, `make test` passes (Audit-mode reports do not fire alerts).
- [x] #2 Through Git: a commit that breaks an Enforce policy is denied, the `Kustomization` fails and Gitea marks the commit red (observability 07); its revert recovers both.
- [x] #3 A generated tenant namespace gets its NetworkPolicy and quota; deleting them brings them back.
- [x] #4 `make validate` reports the same violation before it reaches the cluster.
- [x] #5 Turned off again, a fresh clone still reaches the Baseline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Filed as "Introduce Kyverno" from the README's TODO.
2026-12-21 — Triage: kept for learning and experimentation (not deleted with
the never-worked leftovers); rescoped to this spike, `ready-for-agent`.
2026-12-22 — Turned on and proven; off again on a fresh clone. Kyverno
v1.20.0 (chart 3.10.0) with the CEL policy types (`policies.kyverno.io/v1`;
`ClusterPolicy` is deprecated in 1.20) in `apps/infra/kyverno-policies`:
`restrict-images` (Deny: ghcr.io/stefanprodan/ and ghcr.io/fluxcd/, pinned,
no `:latest`), `require-requests` (Audit), `pod-defaults` (mutates new pods:
`app.kubernetes.io/part-of` and requests where missing; pods only, so it does
not fight Flux over Deployments), `tenant-namespace` (generates
`default-deny-ingress` and `tenant-quota`, synchronized),
`flux-tenant-sources` / `flux-tenant-reconcilers` (Deny: tenant sources only
a GitRepository on the in-cluster Gitea; tenant Kustomizations and
HelmReleases set `serviceAccountName` and use no other namespace's sources),
and `podinfo-signed` (Deny: cosign keyless, podinfo's
`release.yml@refs/tags/*` via GitHub's OIDC issuer; podinfo 7.x is signed as
a Sigstore bundle). Scope by namespace label: `flux-conductr.dev/guarded`
(`acme`, `tenant-demo`) and `flux-conductr.dev/tenant` (`tenant-demo`). The
demo tenant (`apps/apps/tenant-demo`) syncs `apps/tenants/demo` as its own
service account; its pod gets requests from `pod-defaults`, so the quota
admits it.
Evidence: with all on, `make test` passed; only Watchdog fired. Through
Git, a Deployment with `nginx:latest` in `acme` was denied ("images must
come from ..."), `apps-acme` failed and Gitea's combined status turned
`failure` (`kustomization/apps-acme`), all else `success`; the revert
recovered both. Deleting `tenant-quota` recreated it (new UID); changing
`default-deny-ingress` was reverted. `make validate` failed on the same
`:latest` image before any push. A server dry run of `podinfo:5.0.0`
(unsigned) was denied, `7.1.0` admitted. Prometheus scrapes the four
controllers; the chart's Grafana dashboard queries the CEL policy metrics.
Kyverno's PolicyReports showed acme's pods passing; pods created before
Kyverno are not mutated (background reports for the mutation are off).
Limits: `make validate` checks only the Deny ValidatingPolicies, against
plain manifests (not what a HelmRelease renders, not signatures); the demo
tenant needs `GIT_SERVER=gitea`, since its sources are only allowed from
Gitea. `make set-gitops-rev` now sets its branch too.
2026-12-22 — Off again: after `make cluster-down` / `make cluster-up`, `make test` passed (150s); 11 Kustomizations Ready, no `kyverno` or `tenant-demo` namespace. Done.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f)): a Trial comes up with every cold rebuild. Kyverno, off, is no Trial now; 04 (FLUX-4) decides whether it comes up with every rebuild or stays an off part.

---
<!-- COMMENTS:END -->
