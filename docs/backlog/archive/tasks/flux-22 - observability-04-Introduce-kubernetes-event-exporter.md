---
id: FLUX-22
title: 'observability 04: Introduce kubernetes-event-exporter'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.398Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 22000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Introduce [`resmoio/kubernetes-event-exporter`](https://github.com/resmoio/kubernetes-event-exporter). A release exists in `infrastructure/lib/observability/release-kubernetes-event-exporter.yaml` but is commented out.

Status before the conversion: wontfix — folded into 08 (logs)
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Folded into 08: without a log store the events have nowhere useful to go. The old release (chart 0.1.0) stays off until 08 decides how events are collected.

---
<!-- COMMENTS:END -->
