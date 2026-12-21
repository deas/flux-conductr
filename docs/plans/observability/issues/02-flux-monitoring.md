# 02 — Flux monitoring with Grafana/Prometheus

Status: done
Blocked by: none

Follow the [Flux monitoring guide](https://fluxcd.io/flux/guides/monitoring/) (`infrastructure/lib/sources/flux-monitoring.yaml` and `infrastructure/lib/observability/flux-monitoring.yaml` exist but are not enabled).

## Comments

2026-12-21 — Folded into baseline 04.

2026-12-21 — Done in baseline 04: kube-state-metrics `gotk_resource_info`, the PodMonitor and the current dashboards from flux2-monitoring-example. Close it?

2026-12-21 — Closed: done in baseline 04. The unused `flux-monitoring.yaml` and its source are deleted.
