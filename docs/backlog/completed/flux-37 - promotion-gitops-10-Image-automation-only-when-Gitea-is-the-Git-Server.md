---
id: FLUX-37
title: 'promotion-gitops 10: Image automation only when Gitea is the Git Server'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.724Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 37000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
  - at: '2027-01-01T12:30:56Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**Why:** [ADR 0004](../../adr/0004-main-only-branch-per-app-stages.md).
Image automation pushes to the Tracked Branch, which becomes `main`. On
GitHub `main` is the Release, and only a human moves it. Today the bot
cannot push there anyway: OpenTofu creates `gitea-auth` for Gitea only, so
with `GIT_SERVER=github` `ImageUpdateAutomation/podinfo` is not Ready (the
Backlog's open item).

**What:**

Not part of this: the podinfo promotion provider is Gitea-only too (a
`GiteaTag`); nothing shows it breaks the Baseline on GitHub. A Backlog line
records it.

Proven on the cluster with Ticket 11's cold rebuild: on Gitea,
`ImageUpdateAutomation/podinfo` is Ready.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 As committed, image automation is not deployed: a render of the checkout holds no `ImageRepository`, `ImagePolicy`, `ImageUpdateAutomation` or its `GitRepository`.
- [x] #2 The commit `tools/gitops-push` adds in its temporary clone turns it on, beside the URL rewrite, when the Git Server is Gitea. The switch is one documented `make` target, as `set-gitops-repo` is for the URLs.
- [x] #3 A static check proves both: off in the checkout, on in the rewritten copy. It runs with the Static checks, without a cluster.
- [x] #4 The script's header, `docs/workflow.md`, README and `AGENTS.md` say that Gitea's copy differs from the checkout by more than its URLs.
- [x] #5 The Backlog's item ("A deploy key Secret, or automation off for GitHub?") is closed against this Ticket.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-24 — Written from the grilling session that led to ADR 0004.
Considered and turned down there: a side branch on GitHub (needs a write
deploy key), write access to GitHub's `main`, and a `suspend:` variable set
by OpenTofu (cannot remove objects, and only a live cluster on GitHub could
prove it).
2026-12-24 — Built on `wip` (`39051e3`). The switch is the Flux
Kustomization itself, not the folder: `apps-flux-system` moved from
`envs/local/apps.yaml` to `envs/local/image-automation.yaml`, which
`envs/local/kustomization.yaml` does not list. (Emptying
`apps/apps/flux-system/kustomization.yaml` would not work: kustomize
refuses a kustomization with no resources.) `make enable-image-automation`
lists the file; `tools/gitops-push` runs it in its temporary clone when
`REPO_URL` is the in-cluster Gitea's (`tools/gitea url`), so another repo
URL gets none either. The check in `tools/validate.sh` looks for a Flux
Kustomization with path `./apps/apps/flux-system` in the render of
`envs/local`: absent as committed, present after the target, and that
render passes kubeconform. Proven without a cluster:
- `make fmt`, `make lint`, `make validate`, `make test-unit` pass.
- With the file listed in the working tree, the check's condition trips.
- `tools/gitops-push` against two throwaway bare repos: with the in-cluster
  Gitea's URL the pushed copy lists `image-automation.yaml`; with another
  URL it does not; both have their URLs rewritten.
Not run on a cluster: Ticket 11's cold rebuild shows
`ImageUpdateAutomation/podinfo` Ready on Gitea. The running cluster still
has the objects from the old `wip`, and its next push leaves them in place.

---
<!-- COMMENTS:END -->
