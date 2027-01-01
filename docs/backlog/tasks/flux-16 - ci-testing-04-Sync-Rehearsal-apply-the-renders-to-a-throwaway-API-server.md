---
id: FLUX-16
title: 'ci-testing 04: Sync Rehearsal: apply the renders to a throwaway API server'
status: needs-human
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.045Z'
labels: []
milestone: m-2
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 16000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: needs-human
  - at: '2027-01-01T12:30:54Z'
    checked: {ac: [1, 2, 3, 4, 5, 7]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
argocd-conductr's [sync-rehearsal Plan](https://github.com/deas/argocd-conductr/blob/main/docs/plans/sync-rehearsal/spec.md)
replaces kubeconform with a Sync Rehearsal: every rendered manifest is
applied server-side (`fieldValidation=Strict`, for real) to a throwaway
API server with no controllers (envtest's kube-apiserver + etcd, pinned
through mise). CRDs go first, then namespaces, then everything else. Its
reason holds here too: kubeconform passes what the API server refuses, and
`-ignore-missing-schemas` lets every custom resource through unchecked.

The Flux version: render each Kustomization in `envs/local` (its path,
with `postBuild` defaults substituted) and apply them the same way. CRs
whose CRD is registered at runtime are named in a checked-in list, with the
reason, never skipped. It runs in Lanes and gates `make gitea-push`
(`REHEARSAL=skip` overrides it). kubeconform retires in the same change.

Wait until the sibling's version runs and its spec settles; then port it
at the same envtest version.

Status before the conversion: ready-for-human — built and proven on the cluster; CI remains
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `make rehearsal` renders every Flux object from `envs/local` and applies it to an envtest API server; passes on this repo.
- [x] #2 An unknown field, a missing namespace, an object without a namespace, a CR without a CRD and a chart that does not render each fail, named.
- [x] #3 The verdict is a pure function with unit tests.
- [x] #4 `make gitea-push` refuses a commit that fails; `REHEARSAL=skip` overrides it, loudly.
- [x] #5 kubeconform is gone; the test workflow runs the Rehearsal.
- [ ] #6 CI passes on the change.
- [x] #7 Proven on a cluster: a breaking commit is refused, the next good one is pushed and reaches the Baseline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-22 — Filed after reviewing argocd-conductr's `main` (`0dbf8ea`).
Decision: follow the sibling. Its nightly cold rebuild (same Plan) is not
mirrored for now: revisit after its two-week trial.

2026-12-29 — The sibling's Sync Rehearsal is built (its sync-rehearsal
Tickets 01 to 04 are `done`; CI not recorded as seen passing) and gates its
`make gitea-push`. The wait is over; this Ticket needs a human's triage.
2026-12-29 — Built, on the human's go-ahead. `tools/render-env.sh` renders
with Flux's own CLIs (`flux build`, `flux-operator build`) and `helm
template`; the verdict and the apply are the sibling's, by Flux object
instead of Argo CD app. No runtime CRD is needed. About 15 s, against the
sibling's 40. Differences: an object without a namespace is refused, as Flux
does; `make cluster-up` rehearses before it creates the cluster, since the
push happens inside the tofu apply. kubeconform's check of off parts'
schemas goes with it; `make validate` still builds them.

2026-12-29 — Proven on the cluster: a commit with `.spec.replica` on podinfo
was refused with Gitea's `main` at `b87edea` before and after; `be24136` was
pushed, every Kustomization went Ready at it and `make test` passed. CI will
not run the Rehearsal by itself: promotion-gitops 11 notes that the `test`
workflow is disabled on GitHub.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:30:55Z by @claude

> The Sync Rehearsal is built and proven on the cluster; only the CI run is open (criterion 6). The `test` workflow that runs it is disabled on GitHub. Will you enable it there, under Actions? An agent then checks the next run and ticks the criterion. If it should stay off, say so, and the criterion is dropped.
<!-- SECTION:QUESTIONS:END -->
