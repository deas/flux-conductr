---
id: FLUX-4
title: 'auth-security 04: Kyverno: on with every rebuild, or an off part'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.130Z'
labels: []
milestone: m-0
dependencies: []
documentation:
  - docs/plans/auth-security/spec.md
type: task
ordinal: 4000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
  - at: '2027-01-01T12:30:54Z'
    checked: {ac: [1]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The Kyverno spike (03 (FLUX-3)) was proven and then turned off on a
fresh clone, as a Trial was defined then. On 2026-12-22 the Trial definition
changed across the siblings
(argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f)):
a Trial comes up with every cold rebuild, and the cluster is healthy without
it. Kyverno, off and with its Ticket done, is no Trial now but an off part,
like Knative. Pick one:

- **On, as a Trial:** uncomment `infra-kyverno`, `infra-kyverno-policies`,
  `apps-tenant-demo` and the source; every rebuild then runs the policies
  (Deny on unpinned or unlisted images and unsigned podinfo in `acme`).
  `make test` passed with it on (03's evidence); a cold rebuild takes about
  a minute longer.
- **Off part:** keep it as it is; drop "Trial" from its comments and the
  README, and it comes back only with a new claimed Ticket.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On: a cold rebuild brings it up and `make test` passes; with its Kustomizations removed the cluster still reaches the Baseline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-22 — Filed because the Trial definition changed (argocd-conductr
`9651e4f`); until decided, the comments call it off, not a Trial.
2026-12-22 — Decision (the user's, via the session aligning the siblings):
Kyverno comes up with every cold rebuild, as a Trial. Switched on: the
`infra-kyverno`, `infra-kyverno-policies` and `apps-tenant-demo`
Kustomizations in `envs/local/`, the source in `apps/infra/sources`; the
comments there, in the HelmRelease and `tools/validate.sh` say "a Trial";
README and AGENTS list it with the order. `make validate` passes. Kept at
chart 3.10.0 / Kyverno v1.20.0: it becomes a Shared Component with
argocd-conductr, which ports this setup in its auth-security 02.
Open step: a cold rebuild with `make test`, and the Baseline with its
Kustomizations removed. That runs in the Main checkout when the user says
so; then this Ticket is done.
2026-12-22 — Proven, on the user's go; done.
- Cold rebuild: `make cluster-down` (it also forgot the kube context, as
  promotion-gitops 08 added), `make cluster-up` (07:56–07:58) and
  `make test` passed (286 s). All 15 Kustomizations Ready, including the
  three Kyverno ones; the tenant got its NetworkPolicy and quota, and its
  pod its default requests.
- Removed: the probe `6a4120c` (the three Kustomizations deleted), pushed
  to Gitea. Flux pruned Kyverno and the tenant, and `make test` passed. The
  revert `f84aaed` brought all three back, and `make test` passed again.
- Finding: removing Kyverno leaves its ten admission webhooks and 20 CRDs
  behind. Kyverno registers the webhooks itself, and its uninstall hook
  (`webhooksCleanup`, on by default) did not clean them, most likely because
  Flux pruned the `kyverno` namespace together with the HelmRelease. Eight
  fail closed, but only on Kyverno's own kinds and on objects labelled
  `generate.kyverno.io/policy-name`, so ordinary objects were still
  admitted (server dry-runs of a ConfigMap, a Pod and a Namespace). It
  matters only for turning Kyverno off on a running cluster; a rebuild
  does not have them. If needed, a follow-up keeps the namespace outside
  the pruned Kustomization, or deletes the webhooks when turning it off.
2026-12-22 — Follow-up for the leftover webhooks: the `kyverno` namespace
carries `kustomize.toolkit.fluxcd.io/prune: disabled`, so removing the
Kustomizations deletes the HelmRelease while the namespace stays and the
chart's pre-delete hooks (scale to zero, remove webhooks) can run. The CRDs
stay by the chart's design (`helm.sh/resource-policy: keep`). Open: a removal
probe on the cluster showing no Kyverno webhook is left.
2026-12-22 — Removal probe with the fix, on the running cluster: `73fc4f2`
removed the three Kyverno Kustomizations; within about 20 s of the
HelmRelease going, all ten webhooks were gone (the hooks ran). Left: the
empty `kyverno` namespace and 5 CRDs (resource-policy keep). The revert
`363afb2` brought all back (22 Kustomizations Ready, ten webhooks, the
tenant's NetworkPolicy and quota). `make test` passed afterwards (its first
run failed only on `NodeFilesystemSpaceFillingUp`: the host disk at 91%,
firing since 18:54, before this change; passed once space was freed).

---
<!-- COMMENTS:END -->
