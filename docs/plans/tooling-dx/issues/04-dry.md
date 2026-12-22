# 04 — Deduplicate / DRY things

Status: done
Blocked by: none

Deduplicate repeated manifests and settings across `infrastructure/` and `clusters/`.

## Comments
2026-12-21 — Triage: needs-info — too vague to act on: name the concrete duplicates first.
2026-12-21 — Related: [07 sibling repo layout](./07-sibling-repo-layout.md) removes the tiers that duplicate settings; 04 may close with it.
2026-12-22 — 07 is done: the per-Kustomization settings are written once, as a patch in `envs/local/kustomization.yaml`; the `infrastructure/{common,local}` tiers are gone.
2026-12-22 — Decision: closed as done: the duplication it was filed for went with 07 (the shared settings are one patch in `envs/local/kustomization.yaml`). Reopen with a concrete duplicate.
