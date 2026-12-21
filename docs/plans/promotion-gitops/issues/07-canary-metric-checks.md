# 07 — Metric checks for the podinfo canary

Status: claimed @claude
Blocked by: none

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

## What to do

- Scrape podinfo's pods (a `PodMonitor` in `apps/local/acme/`).
- The Flagger load tester (`flagger/loadtester` chart, exact version) in
  `acme`.
- `MetricTemplate`s on Prometheus (`prometheus-operated.monitoring:9090`):
  the canary pods' success rate (non-5xx share) and p99 latency, without
  the probe paths (`healthz`, `readyz`).
- The `Canary`: a pre-rollout smoke test, a load test against
  `podinfo-canary`, and both metrics with thresholds.

## Acceptance

- [ ] A good image (or a restart via a pod annotation) promotes, with the
      metric checks passing on load-test traffic.
- [ ] A bad canary rolls back: e.g. podinfo's fault injection
      (`PODINFO_RANDOM_ERROR`) on the canary only, reverted afterwards.
- [ ] `make validate` and `make test` pass.

## Not here

A steady-state check that the app answers (an alert the Baseline would
catch, e.g. blackbox probes or an Envoy 5xx rule): that is a separate gap,
nearer observability 07.

## Comments

2026-12-21 — Filed from the Backlog item "The podinfo canary has no metric
checks".
