---
id: FLUX-48
title: 'trials 01: Crossplane spike: a self-service `App` on the platform'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.399Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 48000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial (kept for learning and experimentation)

Rescoped from "explore its cloud providers": cloud providers need accounts
(decision 2 of the baseline grilling: none). Instead, Crossplane builds a
small platform API from the parts this cluster already runs, and talks to an
external API that is here: Gitea.

Today `apps/infra/crossplane` is off and stale (HelmRelease
`v2beta1`, chart 1.11.3).

### Steps

1. **Check first:** Crossplane chart 2.5.0 (latest stable on 2026-12-21);
   its v2 composes plain Kubernetes objects without a provider. The current
   provider-http (crossplane-contrib) and whether it fits Gitea's API.
2. **Install:** upgrade `apps/infra/crossplane` (HelmRelease `v2`,
   exact pin, a composition function such as function-go-templating or
   function-patch-and-transform), with its own Kustomization in
   `envs/local/infrastructure.yaml`.
3. **An `App` API:** an XRD and a Composition; an `App` (`image`,
   `replicas`, `port`) becomes a Deployment, a Service, an `HTTPRoute` on the
   Gateway `local`, and a blackbox `Probe` with its alert (observability 09).
   Flux applies an `App` from Git and waits for it to be Ready.
4. **A provider with Gitea as the "cloud":** provider-http creates the
   `App`'s own Gitea repo and push hook: managed resources, provider
   credentials (a Secret made at bootstrap, as for observability 07) and
   drift.
5. **Lifecycle:** change `replicas` in Git, it follows; delete the `App` in
   Git, everything it made goes.

### Sibling

`argocd-conductr`'s
trials 02 Crossplane (ARGO-94 in argocd-conductr)
(`ready-for-human`) wants one Composition provisioning from a claim, synced
by Argo CD. The same `App` definition and Crossplane version in both repos
would make Crossplane a Shared Component; agree on that before step 3.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A second podinfo, made from an `App`, answers through the Gateway and its probe succeeds; its Gitea repo exists.
- [ ] #2 Removing the `App` from Git removes everything it composed, including the Gitea repo.
- [ ] #3 It comes up with every cold rebuild and `make test` passes; with its Kustomizations removed the cluster still reaches the Baseline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-21 — Filed as "Crossplane providers" from the README's TODO.
2026-12-21 — Triage: kept for learning and experimentation; rescoped to this
spike, `ready-for-agent`.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. Acceptance rewritten: on with every rebuild, not off on a fresh clone.

---
<!-- COMMENTS:END -->
