# Flux Conductr

A self-managed GitOps platform: Flux deploys a Kubernetes platform and its
workloads from this repo, on a local cluster first. Sibling of
`argocd-conductr`, which does the same with Argo CD; the two share this
language where the concepts match.

## Language

### Components

**Core Component**:
A component the cluster always runs because the platform needs it. Any other
component is on only while a claimed Ticket backs it.
_Avoid_: default component, standard stack

**Trial**:
A component or flow on the cluster that a claimed Ticket backs but the
Baseline does not depend on. It comes up with every cold rebuild, yet the
cluster is healthy without it. It may graduate to Core Component.
_Avoid_: optional, beta, Experiment (the sibling `ka0s` uses it for Litmus
chaos experiments)

**Shared Component**:
A component this repo and `argocd-conductr` both run; pinned to the same
exact version in both.
_Avoid_: common component

### Health

**Baseline**:
The state a fresh clone plus only the documented Out-of-git Inputs reaches by
itself: every Flux `Kustomization`, `HelmRelease` and source `Ready`, and no
alert firing except `Watchdog`, with no accepted stragglers.
_Avoid_: known stragglers, mostly green

**Out-of-git Input**:
Something the Baseline needs that a clone cannot carry: only the SOPS GPG key,
plus a GitHub deploy key when GitHub is the Git Server. Never a cloud account.
_Avoid_: prerequisite, credentials (when you mean the whole set)

### Git

**Git Server**:
The remote the cluster's Flux reads its config from and image automation
pushes to: the in-cluster Gitea by default, GitHub or another URL when chosen
at cluster creation.
_Avoid_: origin, upstream (when you mean the one Flux reads)

**Tracked Branch**:
The branch on the Git Server the cluster reads and image automation writes:
`wip`. Its automation commits may be ahead of a human's copy and are safe to
overwrite.
_Avoid_: gitops branch, sync branch

**Main checkout**:
The human's clone of the repo; the only copy that owns the running cluster
and its state (tofu state, `tf/terraform.tfvars`, private keys). A Lane is
an agent's worktree beside it.
_Avoid_: primary repo, main worktree

### Promotion

**Stage**:
A promotion step an app moves through (`test` → `prod`), a namespace on the
cluster (`podinfo-test`, `podinfo-prod`); never an env. test runs every
commit of the Tracked Branch, prod the newest release tag, which
`tools/promote` sets (no Kargo here).
_Avoid_: environment (when you mean a Stage)
