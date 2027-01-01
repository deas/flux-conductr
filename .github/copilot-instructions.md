# Copilot instructions

**Flux v2 GitOps** monorepo deploying a Kubernetes platform and its workloads
to a local `kind` cluster bootstrapped by OpenTofu. See `AGENTS.md` and
`README.md` for full detail.

## How change works

State is **declarative**: edit manifests, commit, let Flux reconcile. Do not
`kubectl apply` to mutate cluster state except during bootstrap.

Reconciliation: `flux-system` (created by the `FluxInstance` in
`envs/local/flux-system/flux-instance.yaml`) creates one Kustomization per
component (`envs/local/infrastructure.yaml`, `infra-*`) and app
(`envs/local/apps.yaml`, `apps-*`), ordered by `dependsOn`. Flux syncs a branch
directly: `main`, the only long-lived branch (`docs/adr/0004-*.md`). `postBuild`
substitution is on: write `${var:=default}`, and protect literal `${...}` with
`kustomize.toolkit.fluxcd.io/substitute: disabled`.

## Layout

- `envs/local/` — the Flux entrypoint. `flux-system/` holds the Flux
  Operator, the `FluxInstance` (Flux's version, sync URL and branch) and the
  Git Server's `Receiver`.
- `apps/infra/<component>/` — platform components; one is on when
  `envs/local/infrastructure.yaml` has a Kustomization for it.
- `apps/apps/<app>/` — the sample app podinfo with its Flagger canary, image
  automation (deployed only in the in-cluster Gitea's copy, by
  `tools/gitops-push`).
- `modules/` — Terraform modules for tofu-controller (off).
- `test/` — the Baseline check (Go): `make test` live, `make test-unit` offline.
- `docs/plans/<slug>/` — Plans; `docs/backlog/` — Tickets
  (`docs/agents/issue-tracker.md`).
- `tools/` — Bash helpers. `tf/` — OpenTofu module that brings up everything
  from scratch (`kind` → cilium → Flux Operator → Gitea → `FluxInstance`). The root `Makefile` is the
  front door and drives it: `make cluster-up` wraps `make -C tf apply`.

## Commands

Bootstrap a full `kind` environment from scratch with `make cluster-up`; it
wraps the OpenTofu module in `tf/`; Flux syncs the in-cluster Gitea, which
`make gitea-push` updates with the current branch's commits, pushed as `main`
(`GIT_SERVER=github` deploys GitHub's `main`, the Release, not the
checkout). The Release, `git push origin main` after `make test`, is the
operator's: an agent hands back a pushed `feature-*` branch. `make
cluster-urls` prints the UIs behind the Gateway. In a worktree (an agent's
own, see `AGENTS.md`) run only the static checks below — never the
cluster, `tf` (except `make -C tf generate-docs`), `gitea-push` or `gh-*`
targets. Run `make` for the full list.
CI (`pr.yml`) runs `make fmt`, `make lint`, `make check-tickets`, `make test-unit`; the test workflow runs
`tools/validate.sh` and `make rehearsal` (the Sync Rehearsal: what Flux would
deploy, applied to a throwaway API server; it also gates `make gitea-push`). Tools are pinned in `.tool-versions` and
installed via `mise`.

## Conventions

- Functional style: pure functions, immutability, composition, declarative code.
  No OOP. Small, well-named functions; handle errors via exceptions.
- Secrets: **SOPS** with GPG (`.sops.yaml`). Never commit plaintext secrets or
  private keys.
