# 04 — Deduplicate / DRY things

Status: needs-info
Blocked by: none

Deduplicate repeated manifests and settings across `infrastructure/` and `clusters/`.

## Comments
2026-12-21 — Triage: needs-info — too vague to act on: name the concrete duplicates first.
2026-12-21 — Related: [07 sibling repo layout](./07-sibling-repo-layout.md) removes the tiers that duplicate settings; 04 may close with it.
2026-12-22 — 07 is done: the per-Kustomization settings are written once, as a patch in `envs/local/kustomization.yaml`; the `infrastructure/{common,local}` tiers are gone.
