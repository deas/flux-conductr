# 02 — Naming: Kustomizations as waves

Status: done
Blocked by: none

Naming in general is open. The `infra-controllers` / `infra-configs` `Kustomization` naming borrowed from `flux2-kustomize-helm-example` is not ideal. It's mostly about dependencies, so the `wave` terminology from Argo CD might be a bit better. It is also about concurrency.

## Comments
2026-12-21 — Triage: ready-for-human — a naming choice, best made with the sibling.
2026-12-21 — Related: [07 sibling repo layout](./07-sibling-repo-layout.md) would replace these Kustomizations with one per component.
2026-12-22 — 07 is done: the Kustomizations are now `infra-<component>` and `apps-<app>`, one each, ordered by `dependsOn`; whether "wave" naming is still wanted is open.
2026-12-22 — Decision: keep `infra-<component>` / `apps-<app>` (as ka0s names them, matching `apps/infra` and `apps/apps`); the order lives in `dependsOn`, not in names. No wave numbers.
