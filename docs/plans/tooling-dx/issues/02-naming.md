# 02 — Naming: Kustomizations as waves

Status: needs-triage
Blocked by: none

Naming in general is open. The `infra-controllers` / `infra-configs` `Kustomization` naming borrowed from `flux2-kustomize-helm-example` is not ideal. It's mostly about dependencies, so the `wave` terminology from Argo CD might be a bit better. It is also about concurrency.
