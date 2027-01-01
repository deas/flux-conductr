---
id: FLUX-17
title: 'networking 01: External (M)DNS'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.100Z'
labels: []
milestone: m-3
dependencies: []
documentation:
  - docs/plans/networking/spec.md
type: task
ordinal: 17000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
External (M)DNS. Manifests exist in `apps/infra/external-mdns` but are not enabled.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Triage: ready-for-human — are names like `grafana.local` for the Gateway worth a Trial?
2026-12-22 — Decision: wontfix. The Gateway IP from cloud-provider-kind is on a Docker bridge, where multicast DNS is fragile, and `make cluster-urls` prints the URLs. The manifests in `apps/infra/external-mdns` are deleted.

---
<!-- COMMENTS:END -->
