---
id: FLUX-8
title: 'baseline 04: Versions: latest, exact pins, Shared at the sibling''s'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.419Z'
labels: []
milestone: m-1
dependencies:
  - FLUX-6
  - FLUX-7
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 8000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every enabled chart, `.tool-versions` and the kind node image on its latest
stable release with an exact pin; Shared Components (Cilium, kube-prometheus-stack,
metrics-server, kind node image) at `argocd-conductr`'s exact version.
Enable the Flux monitoring config (observability 02). Fix alerts that fire
permanently on kind (e.g. control-plane scraping), as the sibling did.

Done when: `make test` is green on a fresh cluster.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. `make test` green on a fresh cluster (`make cluster-down`,
`make cluster-up`) after 25 minutes, past the alerts' `for:` windows: only
`Watchdog` fires. Pins: Flux 2.10.2, Flux Operator 0.65.0, kube-prometheus-stack
96.9.1, metrics-server 3.14.0, cilium 1.20.6, kind node v1.36.4 (Shared, at
argocd-conductr's), Gitea 12.7.0, podinfo 7.0.0; tools at their latest
(OpenTofu 1.13.12, helm 4.3.3, sops 3.13.3, …). Flux monitoring follows
flux2-monitoring-example (kube-state-metrics `gotk_resource_info`, PodMonitor,
dashboards) but keeps kube-state-metrics' standard collectors, which the
default alerts need. Control-plane scraping uses the sibling's kubeadm
patches; `kubeProxy` scraping and rules are off (no kube-proxy).

---
<!-- COMMENTS:END -->
