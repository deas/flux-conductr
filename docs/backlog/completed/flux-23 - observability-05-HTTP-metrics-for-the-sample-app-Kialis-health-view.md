---
id: FLUX-23
title: 'observability 05: HTTP metrics for the sample app (Kiali''s health view)'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.497Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 23000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
  - at: '2027-01-01T12:30:55Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kiali went with Istio. The Hubble UI already gives its service map, and the
Hubble flow/drop/DNS/TCP metrics and dashboards are on. What is missing is
Kiali's per-service HTTP view: request rate, errors and latency.

Cilium's L7 visibility broke podinfo on kind (see Comments), so the numbers
come from the Gateway's Envoy proxy instead: it already sees every request
that comes in through the Gateway, per `HTTPRoute`. This covers traffic
entering the cluster, not calls between workloads; that part waits for
tracing (06) or a working L7 path in Cilium.

### What to do

- A `PodMonitor` for the Envoy Gateway proxy pods (`/stats/prometheus` on
  port `metrics`), in `infrastructure/lib/config/monitoring/`.
- A Grafana dashboard "Envoy Gateway routes": requests per second, 5xx ratio
  and p95 latency per route (`envoy_cluster_name="httproute/<ns>/<name>/rule/<n>"`),
  loaded like the Flux dashboards.
- Keep the Hubble `httpV2` metric settings: they light up Cilium's own L7
  dashboard if L7 visibility works one day.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Before the change: evidence whether `hubble_http_requests_total` has series for `acme` (Prometheus query).
- [x] #2 Prometheus has `envoy_cluster_upstream_rq_total` for `httproute/acme/podinfo/rule/0` under traffic through the Gateway.
- [x] #3 The dashboard shows podinfo's rate, error ratio and latency.
- [x] #4 The canary still progresses (Flagger), and `make test` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Filed after deleting Istio, Kiali and Zipkin (`168f6f4`); see the
Backlog item on a mesh coming back as a Trial.

2026-12-21 — Worked, stopped, reverted the policy. Evidence:
- **Before:** after 60 requests through the Gateway, `hubble_http_requests_total`
  had no series at all, and Hubble flows had no L7 type. Confirmed: no HTTP
  metrics without L7 visibility.
- **Kept** (`d2337f8`, `c62611f`): Hubble `httpV2` with
  `labelsContext=source_namespace,source_workload,destination_namespace,destination_workload,traffic_direction`
  (Cilium's own "Hubble L7 HTTP Metrics by Workload" dashboard already ships
  and groups by exactly these, plus a `cluster` label, now added by the
  ServiceMonitor relabeling); `rollOutCiliumPods`, `envoy.rollOutPods` and
  `operator.rollOutPods`, since the agent did not pick up a ConfigMap change
  without a restart.
- **Reverted** (`2abf54c`): the `CiliumNetworkPolicy` `http-visibility`
  (`endpointSelector: {}`, `enableDefaultDeny` off for both directions,
  ingress from `all` on 9898 with `http: [{}]`; server-side dry run valid).
  With it, podinfo was unreachable for about 10 minutes, from the Gateway and
  from inside `acme`: Hubble shows `policy-verdict:L4-Only INGRESS ALLOWED`
  then `to-proxy FORWARDED` for each SYN, repeated, never answered. The
  iptables TPROXY rule to `127.0.0.1:10552` counts the packets, the policy
  route (fwmark 0x200 → table 2004, local) exists, `cilium-envoy` listens on
  `127.0.0.1:10552` (listener `cilium-http-ingress:10552`, no errors), the
  host has `xt_TPROXY`/`xt_socket`, and no drop was recorded. Agent:
  `EnableBPFTProxy: false`, host legacy routing, iptables 1.8.8 (nf_tables),
  Envoy external (DaemonSet). Grafana and Hubble UI through the Gateway kept
  working.
- **Also found:** the Baseline stayed green the whole time - the canary has
  no metric checks and no alert covers an unreachable app.

Next, a human decides:
1. Investigate the proxy path on kind (where the SYN-ACK from Envoy goes:
   rp_filter/martians on the `lxc*` devices, `bpf.tproxy: true`, the embedded
   Envoy instead of the DaemonSet), with the sibling, whose Cilium is the
   same Shared Component; try it on a throwaway pod pair, not podinfo.
2. Or get the HTTP view from Envoy Gateway's own metrics (per route and
   backend, no Cilium L7) - also what the canary metric checks need.

2026-12-21 — Done with the Gateway's Envoy metrics (`19d757f`): PodMonitor
`envoy-gateway-proxy` (target up) and the dashboard "Envoy Gateway routes"
(uid `envoy-gateway-routes`). After 60 requests through the Gateway (all 200):
`httproute/acme/podinfo/rule/0` at 0.24 req/s, p95 0.475 ms, 5xx ratio 0,
also through Grafana's Prometheus data source. Canary `Succeeded`, `make test`
passes. Not covered: calls between workloads (tracing, 06). The same metrics
can feed Flagger's canary checks (Backlog).

---
<!-- COMMENTS:END -->
