---
id: FLUX-40
title: 'tooling-dx 02: Naming: Kustomizations as waves'
status: done
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.930Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 40000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Naming in general is open. The `infra-controllers` / `infra-configs` `Kustomization` naming borrowed from `flux2-kustomize-helm-example` is not ideal. It's mostly about dependencies, so the `wave` terminology from Argo CD might be a bit better. It is also about concurrency.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Triage: ready-for-human — a naming choice, best made with the sibling.
2026-12-21 — Related: 07 sibling repo layout (FLUX-45) would replace these Kustomizations with one per component.
2026-12-22 — 07 is done: the Kustomizations are now `infra-<component>` and `apps-<app>`, one each, ordered by `dependsOn`; whether "wave" naming is still wanted is open.
2026-12-22 — Decision: keep `infra-<component>` / `apps-<app>` (as ka0s names them, matching `apps/infra` and `apps/apps`); the order lives in `dependsOn`, not in names. No wave numbers.

---
<!-- COMMENTS:END -->
