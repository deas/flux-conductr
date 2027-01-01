---
id: FLUX-9
title: 'baseline 05: Envoy Gateway and cloud-provider-kind'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.513Z'
labels: []
milestone: m-1
dependencies:
  - FLUX-8
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 9000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Envoy Gateway (Shared, the sibling's version) with LoadBalancer IPs from
cloud-provider-kind (`argocd-conductr`'s `tools/cloud-provider-kind`,
started by `make cluster-up`). `HTTPRoute`s for Grafana and Hubble UI;
`make cluster-urls` shows them. Drop MetalLB (variable, HTTP fetch, both
modules); pin the coredns module's ref. Shrink `tools/kind-ports` to what
the Gateway does not serve.

Done when: the UIs answer through the Gateway and `make test` stays green.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. Envoy Gateway v1.10.0 (Shared) from its OCI chart; the
Gateway `gateway/local` gets 172.18.0.x from cloud-provider-kind
(`tools/cloud-provider-kind`, the sibling's script; `make cluster-up` starts
it). One listener per UI, so no host names or DNS: Grafana :3000, Hubble UI
:8080 and podinfo :9898 (Flagger's route) all answered 200 through the
Gateway; `make cluster-urls` prints them (`tools/gateway-urls`). Grafana and
Hubble UI are no NodePorts any more; `tools/kind-ports` keeps only the off
parts' (Loki, Zipkin, Istio ingress). MetalLB went with the tofu rewrite in
01; the coredns module is pinned to a commit. The sibling has no
`HTTPRoute`s yet: this listener-per-UI layout is new here.

---
<!-- COMMENTS:END -->
