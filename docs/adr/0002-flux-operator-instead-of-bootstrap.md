# Flux is installed and self-managed by the Flux Operator, not `flux bootstrap`

OpenTofu `helm_release`s the `flux-operator` chart and applies the
`FluxInstance` read from git; from then on Flux manages itself through that
`FluxInstance` (exact `spec.distribution.version`, components, sync source,
patches in `spec.kustomize.patches`). This mirrors argocd-conductr, where tofu
installs Argo CD from the version pinned in git and Argo CD then manages
itself, and it works the same against the in-cluster Gitea as against GitHub.

## Considered Options

- `flux bootstrap github` / the unpinned `deas/terraform-modules//flux`
  module with generated `gotk-components.yaml` and `gotk-sync.yaml`: rejected,
  generated files, a nightly `update-flux` PR to refresh them, and a
  GitHub-centric install path.
- The `fluxcd/flux` provider's `flux_bootstrap_git`: closer to upstream, but
  still writes `gotk-*` files into the repo.

## Consequences

`gotk-components.yaml`, `gotk-sync.yaml`, the `update-flux` workflow and the
"do not hand-edit" rule go away; a Flux upgrade is one exact-version edit a
human makes.
