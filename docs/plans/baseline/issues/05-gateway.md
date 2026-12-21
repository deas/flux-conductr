# 05 — Envoy Gateway and cloud-provider-kind

Status: ready-for-agent
Blocked by: 04

Envoy Gateway (Shared, the sibling's version) with LoadBalancer IPs from
cloud-provider-kind (`argocd-conductr`'s `tools/cloud-provider-kind`,
started by `make cluster-up`). `HTTPRoute`s for Grafana and Hubble UI;
`make cluster-urls` shows them. Drop MetalLB (variable, HTTP fetch, both
modules); pin the coredns module's ref. Shrink `tools/kind-ports` to what
the Gateway does not serve.

Done when: the UIs answer through the Gateway and `make test` stays green.
