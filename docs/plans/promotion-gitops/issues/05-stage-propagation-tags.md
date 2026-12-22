# 05 — Stage propagation without Kargo: tags as Freight

Status: ready-for-agent
Blocked by: none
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

## Approach (A, try first)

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

## Considered, not first

- **B, OCI artifacts as Freight** (closest to Rendered Configs): see 06.
- **Kargo anyway:** its git steps are agent-agnostic, but as far as known it
  has no Flux health step like `argocd-update`; we would pay for Kargo and
  still write verification. Only for exact parity with the sibling.
- **Flux's "promote with GitHub Actions":** an `Alert` on test's upgrade
  triggers CI that opens a PR bumping prod; needs CI on the Git Server
  (Gitea Actions + a runner), heavy for kind.

## Verify first

Nothing here has been run. The Flux Operator 0.65.0 CRDs on the cluster list
`GiteaTag`, `GitHubTag`, `OCIArtifactTag`, provider `schedule` (cron, window)
and `ResourceSet.spec.steps`; check that `GiteaTag` works against the
in-cluster Gitea over plain http with its login.

## Acceptance

- [ ] A sample app (podinfo, or a port of the sibling's `orders`) runs as
      `<app>-test` and `<app>-prod` namespaces on the local cluster.
- [ ] A commit reaches test only; `tools/promote` refuses an unverified
      revision and promotes a verified one; prod then runs it.
- [ ] Rollback to the previous tag works.
- [ ] It comes up with every cold rebuild and `make test` passes; with it
      removed the cluster still reaches the Baseline.

## Comments

2026-12-21 — Filed from a design discussion, open for a human to triage.
2026-12-21 — Triage: ready-for-agent — the design stands as written; start with the `GiteaTag` provider check.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. Acceptance rewritten: on with every rebuild, not off on a fresh clone.
