# 08 — Docs follow the code

Status: done
Blocked by: 01, 03, 05, 06, 07

Align `AGENTS.md`, `README.md` (Core Components, Experiments, URLs),
`tf/README.md` and `.github/copilot-instructions.md` with the code. Start a
`docs/TODO.md` Backlog like `argocd-conductr`'s and update
`docs/agents/issue-tracker.md` accordingly.

Done when: no doc names a removed file, component, variable or tool.

## Comments

2026-12-21 — Done. README (Core Components, Shared Components, off parts,
the Git Server loop, Gateway URLs, CI), AGENTS.md, tf/README.md (inputs table
by hand) and `.github/copilot-instructions.md` follow the code; a grep for
removed files, components, variables and tools (gotk-*, tf-controller, Weave
GitOps, MetalLB, flux-bootstrap, flake, e2e, update-flux, gitops_branch,
clusters/production) finds none outside history notes. `docs/TODO.md` is the
Backlog; `docs/agents/issue-tracker.md` and AGENTS.md point to it.
