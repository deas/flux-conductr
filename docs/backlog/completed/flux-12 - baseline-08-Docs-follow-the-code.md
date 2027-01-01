---
id: FLUX-12
title: 'baseline 08: Docs follow the code'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.760Z'
labels: []
milestone: m-1
dependencies:
  - FLUX-5
  - FLUX-7
  - FLUX-9
  - FLUX-10
  - FLUX-11
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 12000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Align `AGENTS.md`, `README.md` (Core Components, Trials, URLs),
`tf/README.md` and `.github/copilot-instructions.md` with the code. Start a
`docs/TODO.md` Backlog like `argocd-conductr`'s and update
`docs/agents/issue-tracker.md` accordingly.

Done when: no doc names a removed file, component, variable or tool.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. README (Core Components, Shared Components, off parts,
the Git Server loop, Gateway URLs, CI), AGENTS.md, tf/README.md (inputs table
by hand) and `.github/copilot-instructions.md` follow the code; a grep for
removed files, components, variables and tools (gotk-*, tf-controller, Weave
GitOps, MetalLB, flux-bootstrap, flake, e2e, update-flux, gitops_branch,
clusters/production) finds none outside history notes. `docs/TODO.md` is the
Backlog; `docs/agents/issue-tracker.md` and AGENTS.md point to it.

---
<!-- COMMENTS:END -->
