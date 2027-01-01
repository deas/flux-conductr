---
id: FLUX-34
title: 'promotion-gitops 07: Metric checks for the podinfo canary'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.412Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 34000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
  - at: '2027-01-01T12:30:56Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The podinfo `Canary` (baseline 06) has `metrics: []`: Flagger promotes a new
image as soon as the canary pods are ready, even if every request fails.
Earlier today podinfo was unreachable for 10 minutes and nothing noticed.

The Gateway's Envoy metrics (observability 05) cannot judge the canary on
their own: Envoy Gateway makes one Envoy cluster per route rule
(`httproute/acme/podinfo/rule/0`), with the primary and canary pods as
endpoints of it, so its counters mix both. podinfo's own metrics
(`http_request_duration_seconds` on port `http-metrics`, 9797, with a
`status` label) come from each pod, so the canary pods can be measured
alone.

### What to do

- Scrape podinfo's pods (a `PodMonitor` in `apps/local/acme/`).
- The Flagger load tester (`flagger/loadtester` chart, exact version) in
  `acme`.
- `MetricTemplate`s on Prometheus (`prometheus-operated.monitoring:9090`):
  the canary pods' success rate (non-5xx share) and p99 latency, without
  the probe paths (`healthz`, `readyz`).
- The `Canary`: a pre-rollout smoke test, a load test against
  `podinfo-canary`, and both metrics with thresholds.

### Not here

A steady-state check that the app answers (an alert the Baseline would
catch, e.g. blackbox probes or an Envoy 5xx rule): that is a separate gap,
nearer observability 07.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A good image (or a restart via a pod annotation) promotes, with the metric checks passing on load-test traffic.
- [x] #2 A bad canary rolls back: e.g. podinfo's fault injection (`PODINFO_RANDOM_ERROR`) on the canary only, reverted afterwards.
- [x] #3 `make validate` and `make test` pass.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Filed from the Backlog item "The podinfo canary has no metric
checks".

2026-12-21 — Done (`32f3e2e`). Proven both ways through Git, as the Baseline
check was:
- **Bad canary rolls back** (`28769a3`, podinfo `faults.error: true`): the
  smoke test caught one random error, then the analysis halted on
  `success-rate 90.98 < 99` (then 90.43, 89.56) and rolled back after 5 failed
  checks. The canary pod had served 618 load-test requests, 79 of them 5xx;
  the primary kept answering 200 through the Gateway throughout.
- **Good canary promotes** (`ef71718`, the revert): weight 25 → 50 →
  promotion in about 2 minutes; the canary pod served 738 requests, no 5xx.
- `make validate` and `make test` pass.

Worth knowing: the first metric check comes before the load test has data
("no values found"), which counts as one of the 5 allowed failures, and
Flagger's first step to weight 25 happens before any metric check.

---
<!-- COMMENTS:END -->
