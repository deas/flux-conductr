---
id: FLUX-44
title: 'tooling-dx 06: `update-flux` should work on `wip`'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.138Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 44000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The nightly `update-flux` workflow opens its PR against the default branch (`main`), while flux syncs `wip`. Make it target `wip`.

Status before the conversion: wontfix — the workflow goes (ADR 0002)
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-21 — Obsolete: the Flux Operator's FluxInstance replaces gotk-components.yaml and the update-flux workflow (baseline 01, 07).

---
<!-- COMMENTS:END -->
