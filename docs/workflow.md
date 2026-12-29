# Workflow

The root [`Makefile`](../Makefile) is the front door: `make` lists every
target. This doc describes the few **loops** people and agents actually run,
each as a short sequence of steps, in the shape argocd-conductr's
`docs/workflow.md` uses. Terms follow [`CONTEXT.md`](../CONTEXT.md): the
**Main checkout** owns the running cluster, the **Tracked Branch** is what
Flux follows, the **Git Server** is where Flux reads the repo from.

Every loop says:

- **Acts on** — which cluster or Git Server it changes.
- **Main checkout only** — *yes* when it acts on the cluster or a Git
  Server. Any other checkout (a worktree, a second clone) has no tofu state, and
  would build a second cluster under the same name.
- **Needs** — what must be in place first.
- **Done when** — the end state you can observe.

**Which kube context.** No loop relies on the current kube context: other
kind clusters share the kubeconfig, and any of them may be current. `make
test`, `tools/` and the targets that call `kubectl` act on
`kind-$KIND_CLUSTER` (default `kind-flux-conductr`).

## Static checks

**Purpose:** catch mistakes before a commit, without a cluster.
**Acts on:** nothing.
**Main checkout only:** no — the one loop any checkout runs end to end.
**Needs:** the tools (`make install-tools`).

```sh
make fmt                      # tofu fmt --check
make lint                     # go vet + tflint
make validate                 # yq, kustomize build, image automation off, the Kyverno Deny policies
make test-unit                # unit tests, incl. the Tracked Branch and the docs' make targets
make rehearsal                # Sync Rehearsal: what Flux would deploy, on a throwaway API server
make -C tf generate-docs      # after changing tf/variables.tf
```

**Done when:** all of them pass. CI runs the same: the Pull Request
workflow runs `make fmt`, `make lint` and `make test-unit`; the test
workflow runs `tools/validate.sh` and `make rehearsal`.

`make rehearsal` is the Sync Rehearsal (`CONTEXT.md`): it renders the local
cluster with `tools/render-env.sh`, following every Flux object from
`envs/local` (Kustomizations, HelmReleases, the `FluxInstance`, podinfo's prod
`ResourceSet` as if promoted), applies it to a throwaway API server (envtest,
pinned in `.tool-versions`) the way Flux would, and fails naming every Flux
object and manifest the API server refuses. A CR whose CRD is in no render
fails unless `test/runtime-crds.yaml` names its `group`, `kind` and the
`reason` it is registered at runtime; such CRs are reported "not checked",
and an entry no CR uses fails. Nothing needs the file today, so there is
none. Passing is evidence short of the Baseline, never a substitute for it:
no controller runs, so it does not see admission policies, pods that do not
start or a missing `dependsOn`. It needs the network (charts, Flux's
manifests). Off parts are not rehearsed; `make validate` only builds them.

The unit tests include two guards:

- **Tracked Branch.** On every branch, worktrees included, every Tracked
  Branch setting (the `FluxInstance`'s `spec.sync.ref`, image automation's
  and the demo tenant's `branch:`) must name `main`, the only long-lived
  branch ([ADR 0004](./adr/0004-main-only-branch-per-app-stages.md)).
- **Make targets in the docs.** README, AGENTS.md, Copilot's instructions
  and `docs/*.md` may name only `make` targets that the root or `tf/`
  Makefile documents with `##`. Plans and Tickets are dated records and are
  not checked.

## Bring up

**Purpose:** a cluster from nothing — kind node, cilium, Flux Operator,
Gitea, `FluxInstance` — that then manages itself from git.
**Acts on:** a new kind cluster `flux-conductr`, and its in-cluster Gitea.
**Main checkout only:** yes.
**Needs:** the tools and a rootful Docker daemon. No key, no cloud account.

```sh
make cluster-up    # reads GIT_SERVER: gitea (default), github or a repo URL
make test          # the Baseline check
```

**Done when:** `make test` passes — every Flux `Kustomization`,
`HelmRelease` and source Ready, and no alert firing except `Watchdog` (the
Baseline, `CONTEXT.md`).

How it works:

- `cluster-up` drives the OpenTofu module in [`tf/`](../tf) in workspace
  `default` (`sample.tfvars`, plus the optional, gitignored
  `tf/terraform.tfvars`). The engine is `make -C tf apply`; `make
  cluster-up` wraps it, then starts `make cloud-provider-kind` (the
  host-side LoadBalancer helper every kind cluster here shares) and adds
  Gitea's push hook.
- With Gitea, OpenTofu pushes the current branch's **committed** state there
  before Flux starts: commit first.
- Host ports for the NodePorts of off parts are picked once per checkout
  (`tools/kind-ports`). If something else holds one, the apply refuses;
  `make -C tf repick-ports` picks others, and the next apply recreates the
  cluster on them.
- `make cluster-urls` prints the UIs behind the Gateway with their logins.

`make test` waits up to 20 minutes for the Baseline
(`BASELINE_SETTLE_TIMEOUT=30m make test` changes that) and passes as soon as
it holds. A failure names each object that is not Ready and each firing
alert, plus stuck pods as evidence.

## Change

**Purpose:** get a committed change onto the running cluster and check it.
**Acts on:** the Git Server Flux reads (Gitea by default), and through Flux
the cluster.
**Main checkout only:** yes.
**Needs:** a cluster from Bring up.

```sh
# edit manifests, commit, then:
make gitea-push    # Sync Rehearsal, then the current branch's commits to the in-cluster Gitea
make test          # the Baseline still holds
```

**Done when:** the Kustomizations are Ready at the new revision and `make
test` passes. Gitea shows Flux's sync result as a commit status on each
commit.

`gitea-push` pushes the current branch as the Tracked Branch `main` through a
temporary clone (`tools/gitops-push`) that rewrites the repo URLs to Gitea's
and turns image automation on (`make enable-image-automation`); your
checkout and GitHub keep the GitHub URL and deploy no image automation
([ADR 0004](./adr/0004-main-only-branch-per-app-stages.md)). So Gitea's copy
differs from the checkout by more than its URLs. `make validate` checks
both: off as committed, on in Gitea's copy. The extra commit gives every push
new commit hashes, so Flux sees a new revision even when nothing changed.
The push hook makes Flux sync at once. Unreleased work reaches a cluster
only this way: a cluster that reads GitHub (`GIT_SERVER=github`) runs
GitHub's `main`, the Release, not the checkout. Another Git Server: `make
gitops-push PUSH_URL=… REPO_URL=…`.

`gitea-push` first rehearses the committed HEAD (`tools/rehearse-commit`):
uncommitted changes neither help nor hurt it. A commit that fails is not
pushed; the report says why. `REHEARSAL=skip make gitea-push` pushes anyway and says so.
`make cluster-up` with Gitea runs the same check before it creates anything.
`make gitops-push` and a direct `make -C tf apply` do not.

State changes go through this loop, not `kubectl apply` (`AGENTS.md`). To
make Flux read another repo, `make set-gitops-repo NEW_URL=…`.

## Promote

**Purpose:** move podinfo from its test stage to prod (a Trial,
[promotion-gitops 05](./plans/promotion-gitops/issues/05-stage-propagation-tags.md)).
**Acts on:** the Gitea repo (a promotion tag), and through Flux `podinfo-prod`.
**Main checkout only:** yes.
**Needs:** a cluster on Gitea; for a commit not promoted before,
`apps-podinfo-test` Ready at the revision.

```sh
tools/promote podinfo 1.2.0                     # what test runs now
tools/promote podinfo 1.2.1 <promoted sha>      # the rollback
```

**Done when:** `podinfo-prod` is Ready at `v<version>+podinfo`, within the
provider's one-minute interval.

`tools/promote` tags a commit `v<version>+podinfo` on the Gitea repo, only if
test runs it Ready or it was promoted before. A `ResourceSet` makes prod
follow the newest such tag. Gitea starts with no tags, so prod is empty
until the first promotion; a rebuild starts over.

## Release

**Purpose:** publish what the cluster has proven: GitHub's `main` is the
Release ([ADR 0004](./adr/0004-main-only-branch-per-app-stages.md)).
**Acts on:** GitHub's `main`, and every cluster that reads it.
**Main checkout only:** yes — `make test` needs its cluster. Operator only:
an agent hands back a pushed `feature-*` branch (`AGENTS.md`, *Worktrees*).
**Needs:** the change committed on local `main` and pushed to Gitea (Change).

```sh
make test               # the Baseline holds on what Gitea serves
git push origin main
```

**Done when:** `origin/main` is the commit `make test` passed on, and CI is
green on it.

`main` is the only long-lived branch: work on it or on a short-lived branch
(a worktree's) that joins it. The one rule: `make test` passes before `git
push origin main`.

## Tear down

**Purpose:** remove the cluster and forget its OpenTofu state, so the next
Bring up starts clean.
**Acts on:** the cluster, and its Gitea with it (promotion tags included).
**Main checkout only:** yes.
**Needs:** the Main checkout's tofu state.

```sh
make cluster-down
```

**Done when:** `kind get clusters` no longer lists `flux-conductr`, and the
kubeconfig has no `kind-flux-conductr` context.

`cluster-down` runs `make -C tf quick-destroy` (it removes the kind node,
then the state — faster than `tofu destroy`), then drops the cluster's kube
context.

## Operate

Not a loop: tools for looking at a running cluster (Main checkout only).

- `make cluster-urls` — the UIs behind the Gateway, with their logins.
- `make image-summary` — the images running.
- `make all-loadbalancer-services` — the LoadBalancer Services and their
  IP:port.
- The alert sink: `kubectl --context kind-flux-conductr -n monitoring logs
  deploy/alert-sink` shows every alert but `Watchdog`, firing and resolved.

Every other target (keys, registries, Docker restart policy, …) is one-off
setup: `make` lists them with a line each.
