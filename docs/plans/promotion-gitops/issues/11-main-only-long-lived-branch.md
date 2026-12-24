# 11 — `main` is the only long-lived branch

Status: ready-for-agent
Blocked by: 09, 10

Main checkout only from the merge commit on: it moves the cluster from
`wip` to `main`.

**Why:** [ADR 0004](../../../adr/0004-main-only-branch-per-app-stages.md),
which adopts decisions 1 and 2 of argocd-conductr's ADR 0002. Its
[Ticket 14](https://github.com/deas/argocd-conductr/blob/main/docs/plans/promotion-gitops/issues/14-main-only-long-lived-branch.md)
did the same there.

**What:**

- [ ] The Tracked Branch settings name `main`: the `FluxInstance`'s
      `spec.sync.ref`, image automation's three `branch:` lines, the demo
      tenant's, and the off `terraform-hello.yaml`.
- [ ] Gone: `make set-gitops-rev`, `make squash-to-main`,
      `tools/squash-to-main`, the "Release to main" loop and its two rules.
      `docs/workflow.md` gets the Release in their place: `make test`, then
      `git push origin main`; Main checkout only.
- [ ] The guard (`test/tracked_branch*.go`) checks on every branch,
      worktrees included, that the settings name `main`: no skip, no CI
      branch lookup.
- [ ] "Lane" becomes "worktree": `.lane` is deleted, the `AGENTS.md`
      section is "Worktrees" with base `main`, and `docs/workflow.md`,
      Copilot's instructions and the test comment follow. Closed Tickets
      stay as written.
- [ ] Docs name no working branch and point at ADR 0004: README,
      `AGENTS.md`, `.github/copilot-instructions.md`, `docs/workflow.md`,
      `tools/gitops-push`. They say what `GIT_SERVER=github` now means:
      GitHub's `main`, not the checkout. Links to argocd-conductr's files
      read `blob/main/`.
- [ ] The Static checks pass.
- [ ] `main`'s head is one merge commit with two parents, the old `main`
      and `wip`, and `wip`'s tree: `git diff wip main` is empty, `git push
      origin main` is a fast-forward, and the commits the Tickets cite
      resolve from `main`.
- [ ] Proven by a cold rebuild from `main` (the human's go-ahead first):
      `make cluster-down`, `make cluster-up`, `make test` passes;
      `ImageUpdateAutomation/podinfo` is Ready (Ticket 10); one Promotion
      and one rollback of podinfo work (Ticket 09).

For the human, after that:

- [ ] `git push origin main`; CI is green on it.
- [ ] `wip` deleted locally and on `origin`, once argocd-conductr's
      `shared-pins` reads this repo's `main` (`siblingRef` in its
      `test/shared-components.yaml`; its agent was asked on 2026-12-24).
- [ ] `origin/update-flux` deleted: one commit of the retired nightly
      workflow (ADR 0002).
- [ ] `origin/local` tagged `archive/local`, the tag pushed, then the
      branch deleted: 59 commits from 2022 that `main` does not hold.

## Comments

2026-12-24 — Written from the grilling session that led to ADR 0004. A
second `make cluster-up` on the running cluster would also move it (every
apply pushes to Gitea and re-applies the `FluxInstance`); the human chose a
cold rebuild only, since this change touches the bootstrap. The push gate
of the sibling's `gitea-push` (its Sync Rehearsal) is out of scope:
ci-testing 04 keeps its trigger.
