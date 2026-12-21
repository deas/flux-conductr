# 05 — Hubble HTTP metrics for the sample app (Kiali's health view)

Status: ready-for-human — the L7 proxy breaks podinfo on kind; investigate or choose another way (see Comments)
Blocked by: none

Kiali went with Istio. The Hubble UI already gives its service map, and the
Hubble flow/drop/DNS/TCP metrics and dashboards are on. What is missing is
Kiali's per-service HTTP view: request rate, errors and latency between
workloads.

As far as we know, Cilium sees HTTP only on traffic that passes its L7 proxy,
which happens only when a `CiliumNetworkPolicy` with L7 (HTTP) rules selects
the pods, so the `http` Hubble metric is likely empty today. Check that first
on the live cluster.

## What to do

- A permissive L7 `CiliumNetworkPolicy` for namespace `acme` (podinfo,
  primary and canary): allow all HTTP on its port, change nothing else
  that is allowed. Under `apps/local/acme/`.
- Switch the Hubble metric `http` to `httpV2` with workload context
  (`sourceContext`/`destinationContext` = `workload-name|reserved-identity`)
  in `infrastructure/lib/config/cilium/release-cilium.yaml`. Cilium is a
  Shared Component: its version stays argocd-conductr's; a values change is
  fine, but note it in the sibling's Backlog.
- A Grafana dashboard (or panels) for the request rate, error rate and
  latency by source and destination workload, loaded like the other
  dashboards.

## Acceptance

- [x] Before the change: evidence whether `hubble_http_requests_total` has
      series for `acme` (Prometheus query).
- [ ] After: series for podinfo with source and destination workload labels,
      under traffic through the Gateway (e.g. `curl` loop to port 9898).
- [ ] The Hubble UI shows HTTP flows (method, path, status) for `acme`.
- [ ] The canary still progresses (Flagger), and `make test` passes.

## Comments

2026-12-21 — Filed after deleting Istio, Kiali and Zipkin (`168f6f4`); see the
Backlog item on a mesh coming back as an Experiment.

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
