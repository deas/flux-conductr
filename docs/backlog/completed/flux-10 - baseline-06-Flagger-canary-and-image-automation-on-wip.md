---
id: FLUX-10
title: 'baseline 06: Flagger canary and image automation on wip'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.613Z'
labels: []
milestone: m-1
dependencies:
  - FLUX-9
documentation:
  - docs/plans/baseline/spec.md
type: task
ordinal: 10000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Flagger with its Gateway API provider on the Envoy Gateway; podinfo (`acme`)
runs as a canary. Image automation on the current `image.toolkit.fluxcd.io`
API checks out and pushes the Tracked Branch `wip` on the Git Server;
`gitops_branch` goes everywhere. Covers promotion-gitops 01 (canary part).

Done when: a new podinfo tag reaches the cluster through a canary without a
human merge, and `make test` stays green.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Done. Flagger 1.45.0 with `meshProvider: gatewayapi:v1`; the
podinfo `Canary` attaches its `HTTPRoute` to the Gateway's `podinfo`
listener (the chart's Service is off; Flagger owns the Services). Image
automation is on `image.toolkit.fluxcd.io/v1`: `ImagePolicy` range `7.x`, a
`GitRepository` `apps-automation` with write access (`gitea-auth`, created
by OpenTofu) and the `ImageUpdateAutomation` checking out and pushing `wip`
on the Git Server; `gitops_branch` is gone and `make set-gitops-rev` moves
the automation's branch too. Shown: podinfo 6.17.0 pushed to Gitea from a
throwaway branch; automation pushed `1610b27` (6.17.0 → 7.0.0) to `wip` six
seconds after Helm applied 6.17.0; Flagger detected the new revision,
stepped 25% → 50% and promoted; the primary runs 7.0.0. No human merge.
Not done: metric checks in the analysis (Backlog).
2026-12-21 — `make test` green again after 05 and 06, 15 minutes past a rebuild: only Watchdog fires.

---
<!-- COMMENTS:END -->
