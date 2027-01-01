---
id: FLUX-5
title: 'baseline 01: Bootstrap tracer: kind, Cilium, Flux Operator, Gitea'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.175Z'
labels: []
milestone: m-1
dependencies: []
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 5000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`make cluster-up` on an empty laptop brings up the kind cluster (pinned node
image, a Shared Component), Cilium at `argocd-conductr`'s version (with
`kubeProxyReplacementHealthzBindAddr`), the Flux Operator and a
`FluxInstance` read from git with an exact Flux version, and Gitea as the
default Git Server (`GIT_SERVER`, `tools/gitops-push`, a `Receiver` push hook).
Replaces `gotk-components.yaml`, `gotk-sync.yaml` and the unpinned
`deas/terraform-modules//flux` module (ADR 0002).

Done when: `flux-system` is `Ready` from a fresh clone with only the SOPS key.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done on kind v1.36.4: `make cluster-up` creates the cluster,
cilium 1.20.6, the Flux Operator 0.65.0, Gitea 12.7.0, pushes the branch to
Gitea (`tools/gitea push`) and applies the `FluxInstance` (Flux 2.10.2).
`FluxInstance/flux`, `GitRepository/flux-system` (on Gitea),
`Kustomization/flux-system` and `Receiver/gitea-push` are Ready; a
`make gitea-push` was handled by the Receiver and produced a new artifact
within a second. Differences from the plan: Gitea is installed by OpenTofu
before Flux (then adopted by Flux, like cilium), so the first sync already
reads the local branch; Gitea's repo URL is its in-cluster Service, not a
NodePort. No SOPS key was needed: the `sops-gpg` Secret is created empty
without one. The kind node uses this machine's pull-through caches through
`registry_mirrors` (containerd `hosts.toml`, set in the gitignored
`tf/terraform.tfvars`).

---
<!-- COMMENTS:END -->
