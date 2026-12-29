# 04 — Sync Rehearsal: apply the renders to a throwaway API server

Status: ready-for-human — built and proven on the cluster; CI remains
Blocked by: none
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

## Acceptance

- [x] `make rehearsal` renders every Flux object from `envs/local` and applies
      it to an envtest API server; passes on this repo.
- [x] An unknown field, a missing namespace, an object without a namespace, a
      CR without a CRD and a chart that does not render each fail, named.
- [x] The verdict is a pure function with unit tests.
- [x] `make gitea-push` refuses a commit that fails; `REHEARSAL=skip`
      overrides it, loudly.
- [x] kubeconform is gone; the test workflow runs the Rehearsal.
- [ ] CI passes on the change.
- [x] Proven on a cluster: a breaking commit is refused, the next good one is
      pushed and reaches the Baseline.

## Comments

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
