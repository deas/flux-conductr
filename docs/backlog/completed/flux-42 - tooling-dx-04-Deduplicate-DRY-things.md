---
id: FLUX-42
title: 'tooling-dx 04: Deduplicate / DRY things'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.034Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 42000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Deduplicate repeated manifests and settings across `infrastructure/` and `clusters/`.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-21 — Triage: needs-info — too vague to act on: name the concrete duplicates first.
2026-12-21 — Related: 07 sibling repo layout (FLUX-45) removes the tiers that duplicate settings; 04 may close with it.
2026-12-22 — 07 is done: the per-Kustomization settings are written once, as a patch in `envs/local/kustomization.yaml`; the `infrastructure/{common,local}` tiers are gone.
2026-12-22 — Decision: closed as done: the duplication it was filed for went with 07 (the shared settings are one patch in `envs/local/kustomization.yaml`). Reopen with a concrete duplicate.

---
<!-- COMMENTS:END -->
