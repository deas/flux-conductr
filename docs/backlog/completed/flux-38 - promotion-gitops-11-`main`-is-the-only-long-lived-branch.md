---
id: FLUX-38
title: 'promotion-gitops 11: `main` is the only long-lived branch'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.829Z'
labels: []
milestone: m-5
dependencies:
  - FLUX-36
  - FLUX-37
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 38000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
  - at: '2027-01-01T12:30:56Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Main checkout only from the merge commit on: it moves the cluster from
`wip` to `main`.

**Why:** [ADR 0004](../../adr/0004-main-only-branch-per-app-stages.md),
which adopts decisions 1 and 2 of argocd-conductr's ADR 0002. Its
Ticket 14 (ARGO-66 in argocd-conductr)
did the same there.

**What:**

For the human, after that:
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The Tracked Branch settings name `main`: the `FluxInstance`'s `spec.sync.ref`, image automation's three `branch:` lines, the demo tenant's, and the off `terraform-hello.yaml`.
- [x] #2 Gone: `make set-gitops-rev`, `make squash-to-main`, `tools/squash-to-main`, the "Release to main" loop and its two rules. `docs/workflow.md` gets the Release in their place: `make test`, then `git push origin main`; Main checkout only.
- [x] #3 The guard (`test/tracked_branch*.go`) checks on every branch, worktrees included, that the settings name `main`: no skip, no CI branch lookup.
- [x] #4 "Lane" becomes "worktree": `.lane` is deleted, the `AGENTS.md` section is "Worktrees" with base `main`, and `docs/workflow.md`, Copilot's instructions and the test comment follow. Closed Tickets stay as written.
- [x] #5 Docs name no working branch and point at ADR 0004: README, `AGENTS.md`, `.github/copilot-instructions.md`, `docs/workflow.md`, `tools/gitops-push`. They say what `GIT_SERVER=github` now means: GitHub's `main`, not the checkout. Links to argocd-conductr's files read `blob/main/`.
- [x] #6 The Static checks pass.
- [x] #7 `main`'s head is one merge commit with two parents, the old `main` and `wip`, and `wip`'s tree: `git diff wip main` is empty, `git push origin main` is a fast-forward, and the commits the Tickets cite resolve from `main`.
- [x] #8 Proven by a cold rebuild from `main` (the human's go-ahead first): `make cluster-down`, `make cluster-up`, `make test` passes; `ImageUpdateAutomation/podinfo` is Ready (Ticket 10); one Promotion and one rollback of podinfo work (Ticket 09).
- [x] #9 `git push origin main`; CI is green on it.
- [x] #10 `wip` deleted locally and on `origin`, once argocd-conductr's `shared-pins` reads this repo's `main` (`siblingRef` in its `test/shared-components.yaml`; its agent was asked on 2026-12-24) and argocd-conductr's `main` carrying that is pushed to GitHub.
- [x] #11 `origin/update-flux` deleted: one commit of the retired nightly workflow (ADR 0002).
- [x] #12 `origin/local` tagged `archive/local`, the tag pushed, then the branch deleted: 59 commits from 2022 that `main` does not hold.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-24 — Written from the grilling session that led to ADR 0004. A
second `make cluster-up` on the running cluster would also move it (every
apply pushes to Gitea and re-applies the `FluxInstance`); the human chose a
cold rebuild only, since this change touches the bootstrap. The push gate
of the sibling's `gitea-push` (its Sync Rehearsal) is out of scope:
ci-testing 04 keeps its trigger.

2026-12-24 — Built on `wip` (`c6be041`). The guard now matches any branch
name on a ref, branch or revision line of the three files, not only `main`
and `wip`, so a `feature-x` committed there fails too; the skip and the CI
branch lookup are gone. The off `terraform-hello.yaml` names `main` in its
`env` var (not a branch line, so the guard does not read it). Open Tickets'
and the Backlog's links to the sibling read `blob/main/`; closed Tickets
stay as written. ADR 0004's status says built. `make fmt`, `make lint`,
`make validate` and `make test-unit` pass; with `refs/heads/wip` put back
in the `FluxInstance` the guard failed, naming the file and line. `main` is
then one merge commit (`git commit-tree` of `wip`'s tree, parents the old
`main` and `wip`), not pushed. Next: the cold rebuild from `main`, on the
human's go-ahead.

2026-12-24 — argocd-conductr's agent reports `siblingRef: main` committed
there (its tooling-dx 14, `1e3095e` on its local `main`), and `make
shared-pins` passing against this repo's `origin/main` (`2c797f5`). Its
`main` is not pushed yet, so GitHub CI there still reads `wip`: keep
`origin/wip` until that push. The same push makes this repo's `blob/main/`
links to the sibling resolve.

2026-12-24 — Cold rebuild from `main` (`f9782a9`) on the human's go-ahead:
`make cluster-down`, `make cluster-up` (pushed `main` as `main` to Gitea),
`make test` passed. The `FluxInstance` syncs `refs/heads/main`, every
Kustomization at `refs/heads/main@sha1:77f5f54…` (Gitea's copy).
`ImageUpdateAutomation/podinfo` Ready, "repository up-to-date". Promotion
and rollback with Ticket 09's names: `tools/promote podinfo 1.0.0` tagged
`77f5f54` and `podinfo-prod` went Ready at `v1.0.0+podinfo`; after a second
`make gitea-push`, `1.1.0` on `eda0c98` the same; then the rollback
`tools/promote podinfo 1.1.1 77f5f54` and prod was Ready at
`v1.1.1+podinfo@sha1:77f5f54…`. `make test` passed again after it. `main`'s
merge commit is `b624a5b`; two docs commits of this Ticket follow it.

2026-12-24 — Two more checks on the rebuilt cluster, before the push. Image
automation writes to `main`: a throwaway branch with acme's podinfo tag at
`7.0.0`, sent by `make gitea-push`, and the bot pushed `803df96`
("image automation: 7.0.0 -> 7.1.0") onto Gitea's `main`, which Flux
applied (`apps-acme` at it, the HelmRelease's tag `7.1.0`). `tools/promote
podinfo 1.2.0 8543941` (that commit's parent, on Gitea, never promoted, and
test past it), full and short, refused with exit 1; no tag, prod stayed at
`v1.1.1+podinfo`. Then `make gitea-push` from `main` again, the branch
deleted, and `make test` passed at `dffee54`.

2026-12-24 — The human pushed: GitHub's `main` is `2c4c1a1`, and the Pull
Request workflow passed on it
([run](https://github.com/deas/flux-conductr/actions/runs/51535377640)).
The `test` workflow (`tools/validate.sh`) did not run: it is disabled on
GitHub ("disabled_manually"); `make validate` passed locally on `2c4c1a1`.
`origin/wip` stays until argocd-conductr's `main` is pushed.

2026-12-24 — The human pushed argocd-conductr's `main` (`a7364a5`, its
`siblingRef: main`), then removed the old branches. GitHub now holds one
branch, `main` (`312b30b`), and the annotated tag `archive/local` on
`93ce9df`, `origin/local`'s last commit. `wip`, `update-flux` and `local`
are deleted there, and `wip` locally (it was contained in `main`).

---
<!-- COMMENTS:END -->
