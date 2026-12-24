# 09 — A promotion tag, not a release tag

Status: done
Blocked by: none

**Why:** [ADR 0004](../../../adr/0004-main-only-branch-per-app-stages.md)
brings the sibling's term Release: `git push origin main`. This repo says
"release" for podinfo's Promotion, so "an earlier release" would mean two
things. `CONTEXT.md` now has Promotion, and lists "release" under the words
to avoid.

**What:**

- [x] Prose says "promotion tag" and "promoted before": README, `AGENTS.md`,
      `docs/workflow.md`, the Backlog's open lines and the comments in
      `apps/apps/podinfo/`, `envs/local/apps.yaml` and `tools/promote`.
      Closed Tickets are dated records and stay as written.
- [x] The objects follow: `ResourceSetInputProvider/podinfo-releases`
      becomes `podinfo-promotions`, `promotion/releases.yaml` becomes
      `promotions.yaml`, and `released_commit` in `tools/promote` becomes
      `promoted_commit`.
- [x] `make validate` and `make test-unit` pass.

Proven on the cluster with Ticket 11's cold rebuild: one Promotion and one
rollback.

## Comments

2026-12-24 — Written from the grilling session that led to ADR 0004.
2026-12-24 — Built on `wip`. Prose and objects renamed as listed; README's
"signed podinfo releases" (upstream's images) and podinfo's UI message
"release 2" are not this meaning and stay. `make validate` and
`make test-unit` pass. Not yet run on a cluster: the running one still has
`podinfo-releases`, and Ticket 11's cold rebuild proves a Promotion and a
rollback with the new names.
