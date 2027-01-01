---
id: FLUX-20
title: 'observability 02: Flux monitoring with Grafana/Prometheus'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.296Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 20000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Follow the [Flux monitoring guide](https://fluxcd.io/flux/guides/monitoring/) (`infrastructure/lib/sources/flux-monitoring.yaml` and `infrastructure/lib/observability/flux-monitoring.yaml` exist but are not enabled).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Folded into baseline 04.

2026-12-21 — Done in baseline 04: kube-state-metrics `gotk_resource_info`, the PodMonitor and the current dashboards from flux2-monitoring-example. Close it?

2026-12-21 — Closed: done in baseline 04. The unused `flux-monitoring.yaml` and its source are deleted.

---
<!-- COMMENTS:END -->
