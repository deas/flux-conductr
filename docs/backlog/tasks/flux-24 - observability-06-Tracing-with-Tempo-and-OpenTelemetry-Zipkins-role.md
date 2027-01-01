---
id: FLUX-24
title: 'observability 06: Tracing with Tempo and OpenTelemetry (Zipkin''s role)'
status: needs-human
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.594Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 24000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial

Zipkin went with Istio, and with it the spans Istio's sidecars created for
free. Hubble sees connections and requests, not a request's path across
services. This brings tracing back without a mesh, together with
`argocd-conductr`'s
observability 04 "Tracing (Zipkin / Tempo) + OpenTelemetry" (ARGO-33 in argocd-conductr)
(`ready-for-human`, nothing built yet; it also mentions evaluating the Aspire
dashboard).

### Shape

1. **Store and UI:** Grafana Tempo (single binary on kind) as a Grafana data
   source, receiving OTLP. An OpenTelemetry Collector only if needed
   (sampling, fan-out).
2. **Span sources**, cheapest first:
   - Envoy Gateway: tracing in the `EnvoyProxy` (OTLP to Tempo, a sampling
     rate) - spans for every request through the Gateway, no app change.
   - podinfo's own OpenTelemetry support, so its spans join the Gateway's.
   - Not here: eBPF auto-instrumentation (Grafana Beyla / OpenTelemetry
     OBI) for apps that emit nothing - its own Trial.
3. **Service graph from traces:** Tempo's metrics-generator (service graphs,
   span metrics) into Prometheus, shown in Grafana's node graph: the closest
   to Kiali's graph, at L7.

### Decided (with the sibling)

- Tempo (single binary, local PVC, short retention) and the upstream
  OpenTelemetry Collector, as argocd-conductr's 04 decided on 2026-12-22.
  Both are Shared Components: the same exact chart versions in both repos.
- Not the Aspire dashboard, not Zipkin or Jaeger (out of scope there too).
- A Trial: on with every rebuild; the Baseline does not depend on it.
- The sources differ: Argo CD there; the Gateway and podinfo here.

Status before the conversion: ready-for-human — waits on argocd-conductr's observability 04 for the chart versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A request through the Gateway to podinfo shows as one trace in Grafana with the Gateway's and podinfo's spans.
- [ ] #2 Grafana shows a service graph built from traces.
- [ ] #3 It comes up with every cold rebuild and `make test` passes; unless decided Core, the cluster still reaches the Baseline without it.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Filed after deleting Istio, Kiali and Zipkin (`168f6f4`); it
replaces closed 03 (Zipkin → Tempo).
2026-12-22 — Decision: follow the sibling: when argocd-conductr lands Tempo and the OpenTelemetry Collector, port them here at its versions, as a Trial. Until then nothing is built here.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. "Off on a fresh clone" rewritten to match.
2026-12-22 — argocd-conductr's 04 is now `ready-for-agent` (Tempo + the
upstream Collector; Aspire out of scope), nothing built or pinned yet.
"Decide first" answered from it. Still waits on its chart versions.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:30:55Z by @claude

> This waits for ARGO-33 in argocd-conductr, which pins the Tempo and OpenTelemetry Collector versions; nothing to answer here until it is done. Once it is: may an agent port them here, at those versions?
<!-- SECTION:QUESTIONS:END -->
