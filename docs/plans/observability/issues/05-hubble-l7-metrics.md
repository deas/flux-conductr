# 05 — Hubble HTTP metrics for the sample app (Kiali's health view)

Status: ready-for-agent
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

- [ ] Before the change: evidence whether `hubble_http_requests_total` has
      series for `acme` (Prometheus query).
- [ ] After: series for podinfo with source and destination workload labels,
      under traffic through the Gateway (e.g. `curl` loop to port 9898).
- [ ] The Hubble UI shows HTTP flows (method, path, status) for `acme`.
- [ ] The canary still progresses (Flagger), and `make test` passes.

## Comments

2026-12-21 — Filed after deleting Istio, Kiali and Zipkin (`168f6f4`); see the
Backlog item on a mesh coming back as an Experiment.
