# 01 — Bootstrap tracer: kind, Cilium, Flux Operator, Gitea

Status: ready-for-agent
Blocked by: none

`make cluster-up` on an empty laptop brings up the kind cluster (pinned node
image, a Shared Component), Cilium at `argocd-conductr`'s version (with
`kubeProxyReplacementHealthzBindAddr`), the Flux Operator and a
`FluxInstance` read from git with an exact Flux version, and Gitea as the
default Git Server (`GIT_SERVER`, `tools/gitops-push`, a `Receiver` push hook).
Replaces `gotk-components.yaml`, `gotk-sync.yaml` and the unpinned
`deas/terraform-modules//flux` module (ADR 0002).

Done when: `flux-system` is `Ready` from a fresh clone with only the SOPS key.
