---
id: FLUX-11
title: 'baseline 07: Tooling and CI: mise only'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.659Z'
labels: []
milestone: m-1
dependencies: []
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 11000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Retire `flake.nix`, `flake.lock`, `devenv.local.sample.nix` and the direnv
hint; mise pins `kubectl`, `gh`, Go and the rest. Remove the `update-flux`
workflow (ADR 0002). Check `pr.yml` and `test.yaml` still run.

Done when: `make fmt`, `make lint` and `make validate` pass from mise tools only.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. Deleted `flake.nix`, `flake.lock`,
`devenv.local.sample.nix`, `.envrc`, the `update-flux` workflow and, as dead
too, `local-auto-pr.yaml` (it opened `staging` → `production` PRs; neither
branch is used). mise pins `kubectl` 1.36.8 (the kind node's minor) and `gh`
2.108.0 besides the rest. `pr.yml` and `test.yaml` are on current actions
(checkout v7, mise-action v5, cache v6, mise 2026.12.14) and `pr.yml` runs
`make test-unit`. `make fmt`, `make lint`, `make validate` (kubeconform
0.8.0) and `make test-unit` pass with mise's tools.

---
<!-- COMMENTS:END -->
