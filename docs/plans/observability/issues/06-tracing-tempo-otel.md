# 06 — Tracing with Tempo and OpenTelemetry (Zipkin's role)

Status: ready-for-human — waits on argocd-conductr's observability 04
Blocked by: none
Type: Trial

Zipkin went with Istio, and with it the spans Istio's sidecars created for
free. Hubble sees connections and requests, not a request's path across
services. This brings tracing back without a mesh, together with
`argocd-conductr`'s
[observability 04 "Tracing (Zipkin / Tempo) + OpenTelemetry"](https://github.com/deas/argocd-conductr/blob/wip/docs/plans/observability/issues/04-tracing-otel.md)
(`ready-for-human`, nothing built yet; it also mentions evaluating the Aspire
dashboard).

## Shape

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

## Decide first (a human, with the sibling)

- Tempo in both repos: then it is a Shared Component, the same exact version
  in both, and this Ticket and the sibling's 04 move together.
- Tempo vs the Aspire dashboard (the sibling's open question).
- Whether tracing becomes Core later, or stays a Trial (on with every
  rebuild, the Baseline not depending on it).

## Acceptance

- [ ] A request through the Gateway to podinfo shows as one trace in Grafana
      with the Gateway's and podinfo's spans.
- [ ] Grafana shows a service graph built from traces.
- [ ] It comes up with every cold rebuild and `make test` passes; unless
      decided Core, the cluster still reaches the Baseline without it.

## Comments

2026-12-21 — Filed after deleting Istio, Kiali and Zipkin (`168f6f4`); it
replaces closed 03 (Zipkin → Tempo).
2026-12-22 — Decision: follow the sibling: when argocd-conductr lands Tempo and the OpenTelemetry Collector, port them here at its versions, as a Trial. Until then nothing is built here.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. "Off on a fresh clone" rewritten to match.
