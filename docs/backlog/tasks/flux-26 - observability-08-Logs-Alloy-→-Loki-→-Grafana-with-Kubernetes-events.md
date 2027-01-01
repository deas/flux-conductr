---
id: FLUX-26
title: 'observability 08: Logs: Alloy → Loki → Grafana, with Kubernetes events'
status: needs-human
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.799Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 26000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
There are no logs. Baseline 03 turned Loki and Promtail off ("logs come back
with their own Ticket"); this is that Ticket. What is there is stale: the
Loki chart at 4.8.0 (`apps/infra/observability/release-loki.yaml`),
and Promtail, which Grafana deprecated for Alloy. It also takes over 04:
Kubernetes events as logs.

The sibling has the same open Ticket,
observability 06 "Logs pipeline" (ARGO-35 in argocd-conductr)
(`ready-for-human`), with working Loki chart 7.7.0 values (single binary,
filesystem storage, no MinIO) in `apps/infra/loki`. Move together: Loki and
the shipper would be Shared Components at the same versions.

### Shape

- Loki single binary, filesystem storage, the sibling's values.
- Grafana Alloy as the shipper (pod logs), replacing Promtail; delete
  `release-promtail.yaml`.
- Events: Alloy's Kubernetes events source, or the event exporter; decide
  which, then delete the other's leftovers (`tests/events.json`, an unreferenced event dump, was
  deleted on 2026-12-22).
- A Loki data source in Grafana (the kube-prometheus-stack Grafana reads
  `grafana_dashboard`/datasource ConfigMaps).
- Loki's NodePort (30180 in `tools/kind-ports`) goes; Grafana is the way in,
  behind the Gateway.

Status before the conversion: ready-for-human — waits on argocd-conductr's observability 06
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Pod logs and Kubernetes events of `acme` are queryable in Grafana.
- [ ] #2 Versions match the sibling's; decided Core or Trial with it.
- [ ] #3 `make test` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Filed from the observability review; folds in 04.
2026-12-21 — Triage: ready-for-human — decide with the sibling (its observability 06): versions, Core or Trial.
2026-12-22 — Decision: follow the sibling: when argocd-conductr lands Loki and its shipper, port them here at its versions, as a Trial. Until then nothing is built here.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:30:55Z by @claude

> This waits for ARGO-35 in argocd-conductr (logs pipeline), which waits for your decision there; nothing to answer here until it is done. Once it is: may an agent port its Loki and shipper here, at its versions?
<!-- SECTION:QUESTIONS:END -->
