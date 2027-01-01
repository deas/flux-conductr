---
id: FLUX-39
title: 'tooling-dx 01: Migrate make → just'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.879Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 39000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Consider migrating `make` to [`just`](https://github.com/casey/just); dedupe the root `Makefile` and `tf/Makefile` while at it.

Status before the conversion: wontfix — the Makefile stays
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Closed in the baseline grilling: one tool manager (mise), the Makefile stays, like argocd-conductr.

---
<!-- COMMENTS:END -->
