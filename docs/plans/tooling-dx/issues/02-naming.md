# 02 — Naming: Kustomizations as waves

Status: ready-for-human
Blocked by: none

Naming in general is open. The `infra-controllers` / `infra-configs` `Kustomization` naming borrowed from `flux2-kustomize-helm-example` is not ideal. It's mostly about dependencies, so the `wave` terminology from Argo CD might be a bit better. It is also about concurrency.

## Comments
2026-12-21 — Triage: ready-for-human — a naming choice, best made with the sibling.
2026-12-21 — Related: [07 sibling repo layout](./07-sibling-repo-layout.md) would replace these Kustomizations with one per component.
