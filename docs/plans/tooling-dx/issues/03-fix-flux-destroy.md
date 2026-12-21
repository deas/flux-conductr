# 03 — Fix `make -C tf flux-destroy`

Status: needs-triage
Blocked by: none

`flux-destroy` fails with the [json error during kustomizationResourceDiff](https://github.com/kbst/terraform-provider-kustomization/issues/219). The goal: remove everything flux installed in `kind`, so the cluster can be rebuilt from cached images.

## Comments

2026-12-21 — Affected by ADR 0002: Flux is installed by the Flux Operator, not the kustomization provider.

2026-12-21 — `make -C tf flux-destroy` and `module.flux` are gone (ADR 0002, baseline 01). Close it?
