# 03 — Fix `make -C tf flux-destroy`

Status: needs-triage
Blocked by: none

`flux-destroy` fails with the [json error during kustomizationResourceDiff](https://github.com/kbst/terraform-provider-kustomization/issues/219). The goal: remove everything flux installed in `kind`, so the cluster can be rebuilt from cached images.
