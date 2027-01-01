---
id: FLUX-46
title: 'tooling-dx 08: Recordings of the loops, like argocd-conductr''s'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.246Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 46000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
  - at: '2027-01-01T12:30:57Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Scripted sessions (`assets/*.sh`) recorded with asciinema and rendered to the
README's GIFs, ported from argocd-conductr's tooling-dx 11 and 15 to 17.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The Change loop, a refused push, and a promotion with its rollback are recorded, and shown in the README with real time and speed.
- [x] #2 The recordings hold no secret and no path of this machine; the cluster ends back on the checkout's HEAD.
- [x] #3 A cold bring-up is recorded (`make record-bring-up`) and shown in the README: 32 of 32 Kustomizations and HelmReleases Ready after 5:33, `make test` passed at 5:49 (2026-12-29).
<!-- AC:END -->
