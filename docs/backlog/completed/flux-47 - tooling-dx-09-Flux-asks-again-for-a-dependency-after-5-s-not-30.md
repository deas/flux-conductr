---
id: FLUX-47
title: 'tooling-dx 09: Flux asks again for a dependency after 5 s, not 30'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.350Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 47000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
  - at: '2027-01-01T12:30:57Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
kustomize-controller asks again for a dependency that is not Ready only every
30 s by default, so a pushed change waits once per level of `dependsOn`. In
ka0s, four levels deep, one took 108 s to arrive (its tooling-dx 14).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The `FluxInstance` passes `--requeue-dependency=5s` to kustomize-controller, and to no other controller.
- [x] #2 Proven on the cluster: kustomize-controller runs with it, `make test` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-29 — Measured with `make gitea-push`, from the pushed commit to the
last Kustomization in `flux-system` Ready on it (four levels of `dependsOn`
deep), one push each on a warm cluster with no other kind cluster running:
21 s instead of 124. Each level took about 5 s instead of 30. The pushes
changed no component's manifests, so this is the waiting alone.
`make test` passed with the flag on.

---
<!-- COMMENTS:END -->
