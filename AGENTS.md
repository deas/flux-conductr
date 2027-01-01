# AGENTS.md

## What this repo is

A **Flux v2 GitOps** monorepo ("Flux Conductr") that deploys a Kubernetes
platform and its workloads to a local `kind` cluster, bootstrapped by
OpenTofu. It is based on `flux2-kustomize-helm-example`; its sibling
`argocd-conductr` does the same with Argo CD. The change process starts on
localhost; experimentation and production must not conflict.

State is changed **declaratively**: edit manifests, commit, and let Flux
reconcile. Do not `kubectl apply` to mutate cluster state except during initial
bootstrap.

## Guiding principles

Speed and security come first; stability follows from them. **Build for
change** is how we get all three.

- **Speed** (agility): short cycles from localhost to production. Prefer small,
  reversible changes over long preparation.
- **Security**: never traded for speed. If the two conflict, find a faster
  secure way or ask a human maintainer.
- **Stability**: comes from small changes and fast recovery, not from slowing
  down. Accept a recoverable outage; never accept data loss.
- **Build for change**: the next change should be cheap and safe. Keep parts
  small, simple and replaceable, and carry old systems forward in steps rather
  than rewriting them. Don't build for imagined futures: simple code is easier
  to change than flexible code.

The other goals, in [`README.md`](./README.md#goals), are weighed after these.

## Repository layout

- `envs/local/` — the Flux entrypoint for the only cluster (the layout
  `argocd-conductr` and `ka0s` share): `infrastructure.yaml` and `apps.yaml`
  hold one Flux `Kustomization` per component or app; `kustomization.yaml`
  patches in what they share (source, prune, SOPS, `postBuild`).
  `image-automation.yaml` (`apps-flux-system`) is not listed there as
  committed: `tools/gitops-push` lists it in the in-cluster Gitea's copy
  (`make enable-image-automation`), so image automation runs only with
  Gitea as the Git Server (ADR 0004). Never commit it listed.
  - `envs/local/flux-system/` holds Flux itself (ADR 0002): the Flux
    Operator's `HelmRelease`, the `FluxInstance` (Flux's exact version, its
    components, the sync URL and Tracked Branch), the Git Server's
    `Receiver` and the commit-status `Alert`. OpenTofu applies the first two
    at bootstrap; then Flux manages them. The branch is `main`; change the
    URL with `make set-gitops-repo`; customizations go into
    `FluxInstance.spec.kustomize.patches`.
- `apps/infra/<component>/` — one folder per platform component (HelmRelease
  + namespace + kustomization). `apps/infra/sources/` holds every
  `HelmRepository`/`GitRepository`, all in `flux-system`. A component is on
  when `envs/local/infrastructure.yaml` lists a Kustomization for it; off
  parts (Knative, Contour, Crossplane, MetalLB, …) have a folder and no
  Kustomization.
- `apps/apps/<app>/` — the sample podinfo app (`acme`) with its Flagger
  `Canary` (load tester, metric checks), its `Probe` and alert, and
  `flux-system` with its image update automation. `podinfo` runs through two
  stages (a Trial): every commit lands in `stages/test`, and prod runs
  `stages/prod` as of the newest `v<semver>+podinfo` tag on the Git Server,
  which `tools/promote` pushes only for a revision test runs Ready (or an
  commit promoted before, the rollback); `podinfo/tetragon` holds Tetragon's
  policies for both stages. `tenant-demo` is the tenant Kyverno guards. Off
  parts (Terraform CRs, Slack) stay commented in their `kustomization.yaml`.
- `modules/` — Terraform modules for tofu-controller, which is off. Not to be
  confused with `tf/`.
- `tf/` — the OpenTofu module (the cluster-lifecycle **engine**): `make -C tf
  apply` creates the `kind` cluster → cilium → Flux Operator → Gitea → a push
  of the current branch → `FluxInstance`, driven entirely by `tf/main.tf`;
  teardown is `make -C tf quick-destroy`. The root `Makefile`'s `cluster-*`
  targets are the human front door that wrap these.
- `test/` — the Baseline check (Go, Ginkgo): a pure verdict
  (`baseline.go`) with unit tests, the live gather (`cluster_test.go`), and
  unit checks of the Tracked Branch and of the `make` targets the docs name;
  and the Sync Rehearsal (`rehearsal*.go`).
- `tools/` — helper Bash scripts (`gitea`, `gitops-push`,
  `cloud-provider-kind`, `gateway-urls`, `promote`, `validate.sh`, `check-tickets`, `render-env.sh`, `rehearse-commit`, `record-session`, `record-from-clone`, `host-port`,
  `kind-ports`, `gen-keys.sh`, `import-keys.sh`, …).
- `assets/` — the README's recordings: scripted sessions (`*.sh`), what
  asciinema recorded (`*.cast`) and their GIFs (`docs/workflow.md`).
- `keys/` — public ssh/gpg keys (tracked); private keys are generated there
  and gitignored.
- `CONTEXT.md` — the terms in use (Baseline, Core Component, Trial,
  Shared Component, Git Server, Tracked Branch, …). `docs/adr/` — decisions.
  `docs/plans/` — Plans. `docs/backlog/` — Tickets. `docs/workflow.md` — the loops.
  `.github/workflows/` — CI.
- `.sourceignore` limits what flux fetches to `apps/`, `envs/`, `modules/`
  (minus `backend.tf`). New top-level
  directories are invisible to flux unless added there.

## Reconciliation chain

`flux-system` (created by the `FluxInstance`, path `./envs/local`) creates
one Kustomization per component, ordered by `dependsOn`: `infra-sources` →
`infra-gitea`, `infra-observability`,
`infra-envoy-gateway`, `infra-flagger` → `infra-cilium`, `infra-metrics-server`,
`infra-monitoring` and `infra-kyverno` (after observability), `infra-gateway`
(after Envoy Gateway) → `apps-acme` → `apps-flux-system` (in Gitea's copy only); the Kyverno Trial adds
`infra-kyverno-policies` → `apps-tenant-demo`; the stages Trial adds
`apps-podinfo-test` and `apps-podinfo-promotion`, which generates
`podinfo-prod`; the Tetragon Trial adds `infra-tetragon` (after
observability) → `apps-podinfo-tetragon-test`, and `podinfo-prod-tetragon`
with prod. A broken component keeps only
itself and what depends on it from Ready.

- A component whose manifests need another's CRDs (`ServiceMonitor`s, the
  Gateway and its routes, the Cilium release) `dependsOn` it, and the one it
  depends on has `wait: true`.
- Every Kustomization decrypts SOPS (`sops-gpg` secret, empty without the
  key) and runs `postBuild` substitution (`env`), patched in by
  `envs/local/kustomization.yaml`. Write `${var:=default}` for substituted
  values. Literal `${...}` in upstream manifests/dashboards must carry the
  annotation `kustomize.toolkit.fluxcd.io/substitute: disabled`, or flux
  mangles them.
- Branches: `main` is the only long-lived branch (ADR 0004). Flux syncs it
  as the Tracked Branch (`FluxInstance` `spec.sync.ref`), and image
  automation checks out and pushes it on the Git Server
  (`apps/apps/flux-system/automation-podinfo.yaml`). Every branch and
  worktree carries these settings naming `main`, and a unit check
  (`test/tracked_branch.go`) fails when one names another branch. Unreleased
  work reaches a cluster only through Gitea (`make gitea-push` pushes the
  checked-out branch as `main`).
- OpenTofu reads what it installs at bootstrap from the files Flux manages
  it from afterwards: cilium (`apps/infra/cilium/release-cilium.yaml`),
  the Flux Operator and the `FluxInstance` (`envs/local/flux-system/`)
  and Gitea (`apps/infra/gitea/release-gitea.yaml`). Changes there
  affect bootstrap as well as flux.
- Shared Components stay at `argocd-conductr`'s exact versions: a bump in
  one repo is a Ticket in the other. The list, with where each pin sits in
  both repos, is argocd-conductr's `test/shared-components.yaml`; its
  `shared-pins` target reads this repo's `main` on GitHub and fails on any
  mismatch. Moving or renaming a pinned file or field here breaks that
  check, so change the list there in step.

## Bootstrap: one entrypoint

The root `Makefile` is the front door. Its **Clusters** section
(`make cluster-up`, `cluster-down`, `cluster-urls`) brings everything up from
scratch by driving the OpenTofu module in `tf/`, then starts
cloud-provider-kind and adds Gitea's push hook.

- `tf/` is the **engine** (the actual `apply`/`quick-destroy`), co-located with
  the `.tf` it must run beside. `make -C tf apply` still works for tofu-savvy
  use; the root targets wrap it. It runs `tofu init` when `.terraform` is
  missing, creates `kind_cluster.default` first, then reconciles the rest.
  Workspace `default` → `TFVARS=sample.tfvars` → kind cluster
  `flux-conductr`. `tf/terraform.tfvars` is optional, local and auto-loaded
  under it (e.g. `registry_mirrors` for this machine's pull-through caches).
- The Git Server is `GIT_SERVER` (`gitea` by default, `github` or a repo
  URL). With Gitea, every apply pushes the current branch's **committed**
  state there first (`tools/gitea push`), so commit before `cluster-up` or
  `make gitea-push`. `github` deploys GitHub's `main`, the Release, not the
  checkout (ADR 0004).
- The UIs are behind the Gateway (`apps/infra/gateway`), one
  listener per UI (Grafana, Hubble UI, Gitea, Flux, podinfo); `make cluster-urls`
  prints them with their logins. `tools/kind-ports` keeps
  only the NodePorts of off parts (30180 Loki); add or change one there, in its HelmRelease and in the README.
- Other kind clusters (the sibling's, say) share the kubeconfig, and any of
  them may be the current context. So `make test`, `tools/` and the targets
  that call `kubectl` name the context `kind-$KIND_CLUSTER` (default
  `flux-conductr`) instead of using the current one; do the same in new ones.

## Workflow: the loops

The root Makefile's workflow is six loops, each described in
[`docs/workflow.md`](docs/workflow.md) (what it acts on, needs, and when it
is done); `make` lists every target.

| Loop | Core commands | Main checkout only |
| --- | --- | --- |
| Static checks | `make fmt`, `make lint`, `make check-tickets`, `make validate`, `make test-unit`, `make rehearsal` (what CI runs), `make -C tf generate-docs` | no |
| Bring up | `make cluster-up` → `make test` (`GIT_SERVER=gitea` by default, `github` or a repo URL) | yes |
| Change | commit → `make gitea-push` (Sync Rehearsal, then push; `REHEARSAL=skip` overrides) → `make test` (another Git Server: `make gitops-push`) | yes |
| Promote | `tools/promote podinfo <version> [<revision>]` (a Trial) | yes |
| Release (operator only) | `make test` → `git push origin main` (the one rule: `make test` passes first) | yes |
| Tear down | `make cluster-down` | yes |

When you add, rename or remove a target a loop uses, update
`docs/workflow.md` in the same commit. A unit test fails when a doc names a
`make` target that no Makefile documents with `##`.

CI: the **Pull Request** workflow (`.github/workflows/pr.yml`) runs `make fmt`,
`make lint`, `make check-tickets` and `make test-unit`. The **test** workflow runs
`tools/validate.sh` and the Sync Rehearsal (`make rehearsal`). Tools are provisioned with
`jdx/mise-action`. The live `make test` needs a cluster and runs locally.

After changing `tf/variables.tf`, update the generated inputs table in
`tf/README.md` with `make -C tf generate-docs` (`terraform-docs`, configured
in `tf/.terraform-docs.yml`).

## Tooling & environment

- Every tool is pinned in `.tool-versions` and installed with **`mise`**
  (`sops`, `tflint`, `opentofu`, `flux2`, `kustomize`, `yq`,
  `helm`, `go`, `kubectl`, `gh`, `terraform-docs`, `kyverno`, `jq`, `flux-operator`, the envtest API server, `asciinema`); there is no other tool manager. `kubectl`
  stays on the kind node's minor version.
- Two pins follow what the cluster runs: `flux-operator` the chart in
  `envs/local/flux-system/flux-operator.yaml`, envtest the kind node's minor
  version.
- `tools/validate.sh` needs mikefarah `yq` v4 (the pinned one), not the
  Python `yq`.
- Languages present: HCL (`tf/`, `modules/`), YAML, Bash and Go (`test/`).

## Secrets

**SOPS** with GPG: rules in `.sops.yaml` (`*.yaml`, only `data`/`stringData`
encrypted, fingerprint `68789365A466F3CFC4D563AF9C946BF5155242C6`). Encrypt with
`sops -e -i <file>` before committing any secret containing real credentials.
Keys come from `tools/gen-keys.sh`; the private ones in `keys/` are gitignored.
Never commit plaintext secrets, private keys, `tf/terraform.tfvars` or tofu
state. Nothing enabled is encrypted, so the cluster needs no key; the
`sops-gpg` Secret is empty without `keys/flux-conductr-priv.asc`. Secrets
the cluster needs at bootstrap (the Receiver token, Gitea's write access for
image automation, Flux's commit-status token `tools/gitea status-token`) are
created by OpenTofu, not committed. Gitea's admin
login is the chart's public default (`tools/gitea login`), a local throwaway.

## Coding principles

When writing code, you MUST follow these principles:
- Code should be easy to read and understand.
- Keep the code as simple as possible. Avoid unnecessary complexity.
- Use meaningful names for variables, functions, etc. Names should reveal
  intent.
- Functions should be small and do one thing well. They should not exceed a few
  lines.
- Function names should describe the action being performed.
- Prefer fewer arguments in functions. Ideally, aim for no more than two or
  three.
- Only use comments when necessary, as they can become outdated. Instead, strive
  to make the code self-explanatory.
- When comments are used, they should add useful information that is not readily
  apparent from the code itself.
- Properly handle errors and exceptions to ensure the software's robustness.
- Use exceptions rather than error codes for handling errors.
- Consider security implications of the code. Implement security best practices
  to protect against vulnerabilities and attacks.
- Adhere to these 4 principles of Functional Programming:
  1. Pure Functions
  2. Immutability
  3. Function Composition
  4. Declarative Code
- Do not use object oriented programming.

## Agent skills

### Issue tracker

Tickets are in `docs/backlog/`, worked on with the `backlog` command. Plans
are `docs/plans/<slug>/spec.md`. See `docs/agents/issue-tracker.md`. Our rules
win over the tool's own guide (`backlog agent-instructions`). Above all, an
agent stops at `in-review` and never sets `done`.

### Triage labels

See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `CONTEXT.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Worktrees

A worktree is one agent's own git worktree and short-lived branch of this
repo; the human keeps the Main checkout and merges what a worktree hands
back. Several agents can work here at once, each in its own worktree.
This repo's specifics:

- **Base `main`.** Worktrees are cut from `main`, the only long-lived branch
  (ADR 0004), and count as merged once in `main`. They carry its Tracked
  Branch settings unchanged.
- **Hand-back.** An agent's work ends as a pushed `feature-*` branch; the
  operator opens the pull request against `main` and merges it. An agent never
  pushes `main` or a tag to GitHub, never force-pushes a branch it did not
  create, and never merges. The Release, `git push origin main`, is the
  operator's.
- **Single-runtime.** The cluster belongs to the Main checkout. Its
  OpenTofu state (`tf/terraform.tfstate`) and the local `tf/terraform.tfvars`
  are gitignored and stay there, and the kind cluster name is fixed
  (`flux-conductr`). A worktree has no state, so its `make cluster-up` would
  build a second cluster under the same name.
- **Docker.** The cluster needs a rootful Docker daemon. With a rootless one,
  only the Static checks loop runs.
- **Per machine.** Other copies run on the same machine, in other accounts
  too, so no host port or `/tmp` path is fixed. `make cluster-up` publishes
  the NodePort services on host ports picked once per checkout and workspace
  (`tools/kind-ports`, kept in the gitignored `tf/.port-<workspace>-<service>`)
  and prints their URLs; when something else holds one, the apply refuses,
  and `make -C tf repick-ports` picks new ones (the next apply recreates the
  cluster on them). Port-forwards and `run-registry` take a free or kept port
  the same way (`tools/host-port`); `tools/validate.sh` works in a fresh temp
  directory.
- **What a worktree runs:** the static checks, `make fmt`, `make lint`, `make check-tickets`,
  `make validate`, `make test-unit`, `make rehearsal` and
  `make -C tf generate-docs`. Never from a worktree, unless a human says so:
  `make cluster-up`, `cluster-down`, `make test`, `gitea-push`, the `record-*` targets,
  `cloud-provider-kind`, `gh-add-deploy-key`,
  anything else under `make -C tf`, and the targets that act on the Main
  checkout's running cluster (`image-summary`, `all-loadbalancer-services`).
- **Files.** Nothing is copied from the Main checkout: `keys/` private keys,
  the tofu state and `tf/terraform.tfvars` stay there on purpose, so there is
  no `.worktreeinclude` or setup script.
