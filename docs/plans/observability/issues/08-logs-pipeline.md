# 08 — Logs: Alloy → Loki → Grafana, with Kubernetes events

Status: ready-for-human — waits on argocd-conductr's observability 06
Blocked by: none

There are no logs. Baseline 03 turned Loki and Promtail off ("logs come back
with their own Ticket"); this is that Ticket. What is there is stale: the
Loki chart at 4.8.0 (`apps/infra/observability/release-loki.yaml`),
and Promtail, which Grafana deprecated for Alloy. It also takes over 04:
Kubernetes events as logs.

The sibling has the same open Ticket,
[observability 06 "Logs pipeline"](https://github.com/deas/argocd-conductr/blob/wip/docs/plans/observability/issues/06-logs-pipeline.md)
(`ready-for-human`), with working Loki chart 7.7.0 values (single binary,
filesystem storage, no MinIO) in `apps/infra/loki`. Move together: Loki and
the shipper would be Shared Components at the same versions.

## Shape

- Loki single binary, filesystem storage, the sibling's values.
- Grafana Alloy as the shipper (pod logs), replacing Promtail; delete
  `release-promtail.yaml`.
- Events: Alloy's Kubernetes events source, or the event exporter; decide
  which, then delete the other's leftovers, and `tests/events.json` (an
  unreferenced dump of Kubernetes events from 2023).
- A Loki data source in Grafana (the kube-prometheus-stack Grafana reads
  `grafana_dashboard`/datasource ConfigMaps).
- Loki's NodePort (30180 in `tools/kind-ports`) goes; Grafana is the way in,
  behind the Gateway.

## Acceptance

- [ ] Pod logs and Kubernetes events of `acme` are queryable in Grafana.
- [ ] Versions match the sibling's; decided Core or Trial with it.
- [ ] `make test` passes.

## Comments

2026-12-21 — Filed from the observability review; folds in 04.
2026-12-21 — Triage: ready-for-human — decide with the sibling (its observability 06): versions, Core or Trial.
2026-12-22 — Decision: follow the sibling: when argocd-conductr lands Loki and its shipper, port them here at its versions, as a Trial. Until then nothing is built here.
