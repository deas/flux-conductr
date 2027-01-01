---
id: FLUX-41
title: 'tooling-dx 03: Fix `make -C tf flux-destroy`'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.980Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 41000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`flux-destroy` fails with the [json error during kustomizationResourceDiff](https://github.com/kbst/terraform-provider-kustomization/issues/219). The goal: remove everything flux installed in `kind`, so the cluster can be rebuilt from cached images.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Affected by ADR 0002: Flux is installed by the Flux Operator, not the kustomization provider.

2026-12-21 — `make -C tf flux-destroy` and `module.flux` are gone (ADR 0002, baseline 01). Close it?
2026-12-21 — Triage: wontfix — the target and `module.flux` are gone with ADR 0002.

---
<!-- COMMENTS:END -->
