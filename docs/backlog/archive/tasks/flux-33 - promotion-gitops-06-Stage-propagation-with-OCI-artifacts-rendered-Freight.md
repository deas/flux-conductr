---
id: FLUX-33
title: 'promotion-gitops 06: Stage propagation with OCI artifacts (rendered Freight)'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:56Z'
field_updated_at:
  content: '2027-01-01T12:30:56.313Z'
labels: []
milestone: m-5
dependencies:
  - FLUX-32
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 33000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial

The follow-up to 05, closest to the sibling's Rendered Configs: the test
overlay is `kustomize build`-rendered and pushed with `flux push artifact` to
an OCI registry (Gitea's built-in package registry, or `make -C tf
run-registry`). Promotion is `flux tag artifact …:<digest> --tag prod`; prod's
`OCIRepository` follows `prod`, or an `OCIArtifactTag`
`ResourceSetInputProvider` follows a semver range.

- Pros: hydrated, immutable output, diffable (`flux diff artifact`); git stays
  human-only.
- Cons: a registry to run, and a push step per change.

Status before the conversion: wontfix — tags stay; the sibling retired rendered output (ADR 0004)

Blocked by, before the conversion: none (05 done)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The 05 scenario with OCI artifacts in place of git tags, and a comparison with 05 (effort, clarity, what the diff shows) to decide which one stays.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:56Z

---

2026-12-21 — Filed with 05, open for a human to triage.
2026-12-22 — Decision: ready-for-agent once 05 is done; its comparison with 05 decides which approach stays.
2026-12-24 — Closed by the human as `wontfix`, in the session that led to [ADR 0004](../../../adr/0004-main-only-branch-per-app-stages.md): the premise was "closest to the sibling's Rendered Configs", which argocd-conductr retired in its ADR 0002 (nothing is rendered or copied; a promotion moves a pointer to a commit of `main`). A promotion tag already is such a pointer, and this would run a second promotion pipeline beside the first, with a registry and a push per change. What would bring it back: a cluster that can reach a registry but not the Git Server.

---
<!-- COMMENTS:END -->
