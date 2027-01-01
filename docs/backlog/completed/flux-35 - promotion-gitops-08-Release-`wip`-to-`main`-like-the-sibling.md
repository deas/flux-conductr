---
id: FLUX-35
title: 'promotion-gitops 08: Release `wip` to `main`, like the sibling'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.518Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 35000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
  - at: '2027-01-01T12:30:56Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** what argocd-conductr's `main` gained on 2026-12-22
(`263eec8`; its promotion-gitops 09, 12 and tooling-dx 09):

`main` last moved on 2023-09-02 (`a5102c6`, Flux 2.1.0, the old `clusters/`
layout), so a clone of `main` does not match the docs. Out of scope: pushing
`main`, which stays a human's step.

Sibling: promotion-gitops 12 "Script the squash of `wip` onto `main`" (ARGO-64 in argocd-conductr),
promotion-gitops 09 "Tracked-branch guard" (ARGO-61 in argocd-conductr).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `tools/squash-to-main` and `make squash-to-main`: one commit on local `main` holding `wip`'s files, with the Tracked Branch switched to `main` in the same commit (`make set-gitops-rev REV=main`). It refuses when anything but those settings would differ from `wip`, and it never pushes.
- [x] #2 A unit check (`make test-unit`) that every Tracked Branch setting `make set-gitops-rev` moves names the branch being checked, on `main` and `wip`. A `main` that still names `wip` would make a cluster tracking `main` switch itself back to `wip`, because Flux manages its own `FluxInstance`.
- [x] #3 `make cluster-down` removes `kind-$KIND_CLUSTER` from the kubeconfig (`tools/forget-kube-context`): removing the kind nodes leaves it, and a current context naming a cluster that is gone makes every plain `kubectl` hang on "connection refused".
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-22 — Filed from a look at argocd-conductr's `main` (`263eec8`): the
Shared Components are at the same versions in both repos; these three are
what is worth adopting. Claimed.
2026-12-22 — Done (`7f0b03a`). The sibling's script and check, with our
settings: `ref: refs/heads/<branch>` in the `FluxInstance` and `branch:` in
image automation and the demo tenant's sync. The check reads only the files
`make set-gitops-rev` moves, since `apps/infra/sources/gitops-demos.yaml`
names an upstream repo's `main` on purpose. Proven:
- `make test-unit` passes on `wip`; with the `FluxInstance` set to `main` it
  fails with `envs/local/flux-system/flux-instance.yaml:27 names main`.
- In a throwaway clone, `tools/squash-to-main` made one commit on `main`
  whose diff against `wip` is exactly the five branch settings, and the unit
  check passed on that `main`. With a `branch: feature-x` committed on `wip`
  it refused, left `main` alone and returned to a clean `wip`.
- `tools/forget-kube-context` on a throwaway kubeconfig removed the context,
  its cluster and user, unset it as current and left the other contexts.
Not done: the real `main` has not been squashed or pushed. In CI, a pull
request into `main` from a branch carrying `wip`'s settings now fails
`make test-unit`, on purpose.

---
<!-- COMMENTS:END -->
