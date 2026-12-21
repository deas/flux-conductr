# 04 — Introduce kubernetes-event-exporter

Status: wontfix — folded into 08 (logs)
Blocked by: none

Introduce [`resmoio/kubernetes-event-exporter`](https://github.com/resmoio/kubernetes-event-exporter). A release exists in `infrastructure/lib/observability/release-kubernetes-event-exporter.yaml` but is commented out.

## Comments

2026-12-21 — Folded into 08: without a log store the events have nowhere useful to go. The old release (chart 0.1.0) stays off until 08 decides how events are collected.
