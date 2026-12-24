# `main` is the only long-lived branch; Stages stay per app, promoted by a tag

Status: accepted (2026-12-24); built by promotion-gitops 11.

This repo adopts decisions 1 and 2 of argocd-conductr's
[ADR 0002](https://github.com/deas/argocd-conductr/blob/main/docs/adr/0002-one-branch-one-pipeline.md):
every file names `main` as the Tracked Branch, `main` is the only long-lived
branch, unreleased work reaches the cluster only through the in-cluster
Gitea (`make gitea-push` sends the checked-out branch as `main`), and the
Release is `git push origin main` after `make test` passed. The branch name
had become content: five settings named `wip`, and because Flux manages its
own `FluxInstance`, a `main` that named `wip` would have re-pointed a
cluster by itself. That is why `make set-gitops-rev`, `make squash-to-main`,
a guard test and two standing rules existed.

Its decisions 3 to 9 (one Kargo pipeline of whole clusters behind Gate
branches) are not adopted: there is one cluster here. What this repo decides
for itself:

- **Image automation runs only when Gitea is the Git Server.** As committed
  it is not deployed; the commit `tools/gitops-push` adds for Gitea turns it
  on. GitHub's `main` is the Release, and only a human moves it.
- **A Stage stays per app on the one cluster** (`podinfo-test`,
  `podinfo-prod`), and a Promotion puts a promotion tag
  (`v<semver>+<app>`) on a commit the test Stage ran Ready. In the sibling
  a whole cluster holds a Stage and a Gate branch plays the tag's part. The
  two have the same property: prod runs an older, verified commit of the
  Tracked Branch.
- **`wip` joins `main` through one merge commit** carrying `wip`'s tree, so
  the commits the Tickets cite resolve from `main` and nothing is rewritten.

## Considered Options

Image automation on GitHub:

- A side branch the bot pushes to and a human merges: the usual production
  pattern, but it needs a write deploy key, a new Out-of-git Input. Worth a
  Ticket once a long-lived cluster reads GitHub.
- Write access to GitHub's `main`: the Release would no longer be only a
  human's push.
- A variable OpenTofu sets and Flux substitutes into `suspend:`: git would
  be the same on both servers, but substitution cannot remove objects, and
  only a live cluster on GitHub could prove it. The switch in git is proven
  by rendering.

Promotion:

- A Gate branch `stage/prod` in place of the tag: the sibling's rollback
  (move the ref back), but no named, immutable record of what was promoted.
- Retiring the per-app pipeline, as the sibling did: it retired its own
  because it ran beside a whole-cluster pipeline and the two formed no
  single path. With one cluster that problem does not exist, and this repo
  would show no promotion at all.
- A second cluster whose `FluxInstance` reads `stage/cluster-prod`: the
  sibling's model the Flux way. A Plan of its own, not part of this change.
- OCI artifacts as rendered Freight (promotion-gitops 06, `wontfix`): a
  registry to run and a push per change, for rendered output the sibling
  moved away from.

History:

- A last squash: `wip`'s commits would vanish with the branch, or `wip`
  would stay as an archive, a second long-lived branch again.
- Pointing `main` at `wip` with a force push: rewrites the public `main`.

## Consequences

- `make set-gitops-rev`, `make squash-to-main`, `tools/squash-to-main`, the
  "Release to main" loop and its two rules go. The guard becomes: on every
  branch, worktrees included, the Tracked Branch settings name `main`.
- One rule is left: `make test` passes before `git push origin main`.
- `make cluster-up GIT_SERVER=github` from an unreleased checkout deploys
  GitHub's `main`, not the checkout. GitHub means released, Gitea means in
  work. A cold `make cluster-up` on Gitea never reads GitHub.
- Gitea's copy of the repo differs from the checkout by more than its URLs:
  it also carries image automation.
- `main`'s log is granular: every working commit, not one line per release.
- "Release" means the push of `main`, so podinfo's tag is a promotion tag
  and its objects are named after promotions.
- argocd-conductr's `shared-pins` check must read this repo's `main` before
  `wip` is deleted on GitHub.
