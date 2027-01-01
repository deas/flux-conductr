---
id: FLUX-7
title: 'baseline 03: Prune to Core Components'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.325Z'
labels: []
milestone: m-1
dependencies: []
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 7000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Turn off what is not Core (Istio, Kiali, istio-ingress, Knative, external-secrets
and the AWS store, Loki, promtail, event-exporter, Slack provider and alerts,
`Terraform` CRs). Delete `clusters/production`, `apps/production`, the root
copies of the public keys, the placeholder sources (`acme-oci`,
`your-org`), the `e2e` workflow, the `google-secrets` block, `lib/ww-gitops`
and `lib/tf-controller` with their `Terraform` kind patches. Take sources of
off parts out of the default `sources` kustomization.

Done when: `make validate` passes and nothing enabled needs a cloud account.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. Off: Istio, istio-ingress, Kiali, Knative, external-secrets,
Loki, promtail, Slack (secret, provider, alerts, AlertmanagerConfig), the
`Terraform` CRs, and for now Flagger (needs Istio; back in 06) and the image
automation objects (back in 06). Deleted as listed; `secret-github` too (only
the placeholder `acme-github` source used it). `make validate` passes; it now
skips Secrets in kubeconform, since SOPS-encrypted ones carry a `sops` field
(it failed on them before this Ticket). The enabled paths build no encrypted
Secret, so the Baseline needs no SOPS key at all today.

---
<!-- COMMENTS:END -->
