# No service mesh: Cilium, Hubble and Envoy Gateway cover its roles

Istio 1.17 (off for long), Kiali and Zipkin were deleted (`168f6f4`).
argocd-conductr runs no mesh either. Their roles here are covered without
one: Cilium for networking and network policy, Hubble for flows and L7
visibility, Envoy Gateway for north-south traffic and Flagger's canary.
Kiali's HTTP view is Envoy Gateway's request metrics in Grafana
(observability 05); request tracing comes back as OpenTelemetry and Tempo
(observability 06), not from sidecars.

## Considered Options

- Upgrading Istio and turning it on: a second data plane beside Cilium, a
  pinned version argocd-conductr does not share, and sidecars only to get
  telemetry the platform already has.
- Istio ambient beside Cilium: no sidecars, but still a second data plane
  with nothing here that needs it.

## Consequences

Nothing here has mesh identity (mTLS between workloads, L7 authorization) or
east-west traffic control. A Ticket that needs them is a new Trial, e.g.
Istio ambient beside Cilium (or Cilium's own mutual authentication), at a
version agreed with argocd-conductr.
