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
itself: every Flux `Kustomization`, `HelmRelease` and source `Ready` on the
commit the Git Server has, and no alert firing except `Watchdog`, with no
accepted stragglers.
_Avoid_: known stragglers, mostly green

**Out-of-git Input**:
Something the Baseline needs that a clone cannot carry: only the SOPS GPG key,
plus a GitHub deploy key when GitHub is the Git Server. Never a cloud account.
_Avoid_: prerequisite, credentials (when you mean the whole set)

### Git

**Git Server**:
The remote the cluster's Flux reads its config from: the in-cluster Gitea by
default, GitHub or another URL when chosen at cluster creation. Unreleased
work reaches the cluster only through Gitea, which receives the checked-out
branch as `main`. Image automation runs, and pushes, only when Gitea is the
Git Server.
_Avoid_: origin, upstream (when you mean the one Flux reads)

**Tracked Branch**:
The branch on the Git Server the cluster reads: `main`. Git names it, and it
does not change with the branch a human works on. On Gitea, image
automation's commits may be ahead of a human's copy and are safe to
overwrite.
_Avoid_: gitops branch, sync branch, working branch

**Release**:
`git push origin main`, after the Baseline passed on the cluster. It is an
ordinary fast-forward: `main` is the only long-lived branch.
_Avoid_: squash, release tag (that is a promotion tag)

**Sync Rehearsal**:
Applying everything the cluster's Flux objects deploy, the way Flux would
sync them from scratch, to a throwaway API server with no controllers.
Passing proves the API server accepts it, not that it runs: evidence short of
the Baseline, never a substitute for it.
_Avoid_: dry-run, e2e test, integration test

**Main checkout**:
The human's clone of the repo; the only copy that owns the running cluster
and its state (tofu state, `tf/terraform.tfvars`, private keys). An agent's
worktree beside it owns none of that.
_Avoid_: primary repo, main worktree

### Promotion

**Stage**:
A promotion step an app moves through (`test` → `prod`), a namespace on the
cluster (`podinfo-test`, `podinfo-prod`); never an env. test runs every
commit of the Tracked Branch, prod the commit of the newest promotion tag.
This differs from `argocd-conductr`, where a whole cluster holds a Stage and
a Gate branch plays the promotion tag's part.
_Avoid_: environment (when you mean a Stage)

**Promotion**:
Moving an app's prod Stage to a commit of the Tracked Branch that its test
Stage ran Ready, or that was promoted before (the rollback), by putting a
promotion tag on it. A human starts it; there is no Kargo here.
_Avoid_: release (a Release is the push of `main`), deploy
