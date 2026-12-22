# 02 — CI proves the Baseline: kind, `make cluster-up`, `make test`

Status: wontfix
Blocked by: none

Rescoped from "improve the GitHub Actions quality gates beyond `make fmt`,
`make lint` and `tools/validate.sh`". The strongest gate is the Baseline
itself: a workflow that creates a kind cluster on the runner, runs
`make cluster-up` (Gitea, no keys, no account) and `make test`, so every push
proves a fresh clone reaches the Baseline. A local rebuild took about 3.5
minutes on 2026-12-21 (with the pull-through caches; a runner has none).

## Acceptance

- [ ] A workflow on push to `wip` and on pull requests runs cluster-up and
      `make test`, tools from mise (`jdx/mise-action`).
- [ ] It fails when the Baseline is not met (proved with a breaking commit on
      a branch), and uploads Flux's and the test's output on failure.
- [ ] Runtime noted; cloud-provider-kind runs on the runner, or the Gateway
      checks are skipped there with a reason.

## Comments

2026-12-21 — Triage: ready-for-agent — rescoped to a kind run in CI; takes
over ci-testing 01.
2026-12-22 — Triage: wontfix for now — no kind in CI for now; the Baseline is proven locally (`make cluster-up`, `make test`). Reopen when kind in CI is wanted.
