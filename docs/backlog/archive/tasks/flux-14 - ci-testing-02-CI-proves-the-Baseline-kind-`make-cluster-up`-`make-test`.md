---
id: FLUX-14
title: 'ci-testing 02: CI proves the Baseline: kind, `make cluster-up`, `make test`'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.853Z'
labels: []
milestone: m-2
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 14000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Rescoped from "improve the GitHub Actions quality gates beyond `make fmt`,
`make lint` and `tools/validate.sh`". The strongest gate is the Baseline
itself: a workflow that creates a kind cluster on the runner, runs
`make cluster-up` (Gitea, no keys, no account) and `make test`, so every push
proves a fresh clone reaches the Baseline. A local rebuild took about 3.5
minutes on 2026-12-21 (with the pull-through caches; a runner has none).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A workflow on push to `wip` and on pull requests runs cluster-up and `make test`, tools from mise (`jdx/mise-action`).
- [ ] #2 It fails when the Baseline is not met (proved with a breaking commit on a branch), and uploads Flux's and the test's output on failure.
- [ ] #3 Runtime noted; cloud-provider-kind runs on the runner, or the Gateway checks are skipped there with a reason.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Triage: ready-for-agent — rescoped to a kind run in CI; takes
over ci-testing 01.
2026-12-22 — Triage: wontfix for now — no kind in CI for now; the Baseline is proven locally (`make cluster-up`, `make test`). Reopen when kind in CI is wanted.

---
<!-- COMMENTS:END -->
