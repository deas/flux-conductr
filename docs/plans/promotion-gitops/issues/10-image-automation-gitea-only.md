# 10 — Image automation only when Gitea is the Git Server

Status: claimed @claude
Blocked by: none

**Why:** [ADR 0004](../../../adr/0004-main-only-branch-per-app-stages.md).
Image automation pushes to the Tracked Branch, which becomes `main`. On
GitHub `main` is the Release, and only a human moves it. Today the bot
cannot push there anyway: OpenTofu creates `gitea-auth` for Gitea only, so
with `GIT_SERVER=github` `ImageUpdateAutomation/podinfo` is not Ready (the
Backlog's open item).

**What:**

- [ ] As committed, image automation is not deployed: a render of the
      checkout holds no `ImageRepository`, `ImagePolicy`,
      `ImageUpdateAutomation` or its `GitRepository`.
- [ ] The commit `tools/gitops-push` adds in its temporary clone turns it
      on, beside the URL rewrite, when the Git Server is Gitea. The switch
      is one documented `make` target, as `set-gitops-repo` is for the URLs.
- [ ] A static check proves both: off in the checkout, on in the rewritten
      copy. It runs with the Static checks, without a cluster.
- [ ] The script's header, `docs/workflow.md`, README and `AGENTS.md` say
      that Gitea's copy differs from the checkout by more than its URLs.
- [ ] The Backlog's item ("A deploy key Secret, or automation off for
      GitHub?") is closed against this Ticket.

Not part of this: the podinfo promotion provider is Gitea-only too (a
`GiteaTag`); nothing shows it breaks the Baseline on GitHub. A Backlog line
records it.

Proven on the cluster with Ticket 11's cold rebuild: on Gitea,
`ImageUpdateAutomation/podinfo` is Ready.

## Comments

2026-12-24 — Written from the grilling session that led to ADR 0004.
Considered and turned down there: a side branch on GitHub (needs a write
deploy key), write access to GitHub's `main`, and a `suspend:` variable set
by OpenTofu (cannot remove objects, and only a live cluster on GitHub could
prove it).
