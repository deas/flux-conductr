# 04 — Sync Rehearsal: apply the renders to a throwaway API server

Status: needs-triage — after argocd-conductr's sync-rehearsal Plan proves itself
Blocked by: argocd-conductr sync-rehearsal
Type: AFK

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

## Comments

2026-12-22 — Filed after reviewing argocd-conductr's `main` (`0dbf8ea`).
Decision: follow the sibling. Its nightly cold rebuild (same Plan) is not
mirrored for now: revisit after its two-week trial.

2026-12-29 — The sibling's Sync Rehearsal is built (its sync-rehearsal
Tickets 01 to 04 are `done`; CI not recorded as seen passing) and gates its
`make gitea-push`. The wait is over; this Ticket needs a human's triage.
