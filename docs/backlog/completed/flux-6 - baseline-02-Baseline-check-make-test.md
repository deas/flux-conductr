---
id: FLUX-6
title: 'baseline 02: Baseline check: make test'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.276Z'
labels: []
milestone: m-1
dependencies:
  - FLUX-5
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 6000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Port `argocd-conductr`'s `test/` Go suite: plain cluster state (Flux
`Kustomization`s, `HelmRelease`s and sources with their `Ready` condition,
firing alerts, stuck pods as evidence), a pure verdict with unit tests, and a
live gather that waits `BASELINE_SETTLE_TIMEOUT`. `make test` runs it; Go goes
into `.tool-versions`.

Done when: the verdict tests pass, and the live check is shown to fail on a
temporarily broken component and on a temporarily firing alert (both
reverted). It may fail on the real cluster until 04.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. `test/` is the sibling's suite on Flux objects:
`ObjectState` (kind, Ready condition, suspended) for Kustomizations,
HelmReleases, Git/OCI/Helm repositories, HelmCharts and Buckets (OCI
HelmRepositories skipped: Flux keeps no status for them). `make test-unit`
runs the unit tests only. Shown to fail on the live cluster, both reverted:
metrics-server's HelmRelease patched to chart `99.0.0` ("HelmRelease
monitoring/metrics-server is Ready=False: …" and its HelmChart), and a
`PrometheusRule` with `vector(1)` ("alert BaselineProof is firing").

---
<!-- COMMENTS:END -->
