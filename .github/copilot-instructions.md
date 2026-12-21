# Copilot instructions

**Flux v2 GitOps** monorepo deploying a Kubernetes platform and its workloads
to a local `kind` cluster bootstrapped by OpenTofu. See `AGENTS.md` and
`README.md` for full detail.

## How change works

State is **declarative**: edit manifests, commit, let Flux reconcile. Do not
`kubectl apply` to mutate cluster state except during bootstrap.

Reconciliation chain: `flux-system` (created by the `FluxInstance` in
`clusters/local/flux-system/flux-instance.yaml`)
→ `infra-controllers` (`infrastructure/local/controllers`) → `infra-configs`
(`infrastructure/local/configs`) and `apps` (`apps/local`). Flux syncs a branch
directly (currently `wip`; update with `make set-gitops-rev`). `postBuild`
substitution is on: write `${var:=default}`, and protect literal `${...}` with
`kustomize.toolkit.fluxcd.io/substitute: disabled`.

## Layout

- `clusters/local/` — the Flux entrypoint. `flux-system/` holds the Flux
  Operator, the `FluxInstance` (Flux's version, sync URL and branch) and the
  Git Server's `Receiver`.
- `infrastructure/lib/<component>/` — building blocks; `infrastructure/common`
  and `infrastructure/local` select them (`controllers` vs CRD-dependent
  `configs`). Enable/disable by (un)commenting in `kustomization.yaml`.
- `apps/` — the sample app podinfo with its Flagger canary, image automation.
- `modules/` — Terraform modules for tofu-controller (off).
- `test/` — the Baseline check (Go): `make test` live, `make test-unit` offline.
- `docs/plans/<slug>/` — Plans and Tickets (`docs/agents/issue-tracker.md`).
- `tools/` — Bash helpers. `tf/` — OpenTofu module that brings up everything
  from scratch (`kind` → cilium → Flux Operator → Gitea → `FluxInstance`). The root `Makefile` is the
  front door and drives it: `make cluster-up` wraps `make -C tf apply`.

## Commands

Bootstrap a full `kind` environment from scratch with `make cluster-up`; it
wraps the OpenTofu module in `tf/`; Flux syncs the in-cluster Gitea, which
`make gitea-push` updates with the current branch's commits. `make
cluster-urls` prints the UIs behind the Gateway. In a Lane (an agent's own
worktree, see `AGENTS.md`) run only the static checks below — never the
cluster, `tf` (except `make -C tf generate-docs`), `gitea-push` or `gh-*`
targets. Run `make` for the full list.
CI (`pr.yml`) runs `make fmt`, `make lint`, `make test-unit`; the test workflow runs
`tools/validate.sh` (`kubeconform`). Tools are pinned in `.tool-versions` and
installed via `mise`.

## Conventions

- Functional style: pure functions, immutability, composition, declarative code.
  No OOP. Small, well-named functions; handle errors via exceptions.
- Secrets: **SOPS** with GPG (`.sops.yaml`). Never commit plaintext secrets or
  private keys.
