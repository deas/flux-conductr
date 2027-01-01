---
id: FLUX-21
title: 'observability 03: Migrate Zipkin to helm / replace with Tempo'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.349Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 21000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Zipkin is a plain manifest (`infrastructure/lib/istio/zipkin.yaml`). Migrate it to helm or replace it with Tempo.

Status before the conversion: wontfix — Zipkin and Istio are off
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Closed in the baseline grilling: Zipkin only served Istio, which is off. Tracing comes back with its own Ticket.

---
<!-- COMMENTS:END -->
