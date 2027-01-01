---
id: FLUX-27
title: 'observability 09: Alert when podinfo stops answering (the Baseline catches it)'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.906Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 27000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
  - at: '2027-01-01T12:30:55Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
While observability 05's L7 policy broke podinfo for 10 minutes, `make test`
stayed green: the Baseline fails on any firing alert but Watchdog, and no
alert covered an app that does not answer. The canary checks
(promotion-gitops 07) only run during a rollout.

### What to do

- The blackbox exporter (`prometheus-community/prometheus-blackbox-exporter`,
  exact version) in `monitoring`. `argocd-conductr` has values for it but
  does not deploy it, so it is not a Shared Component yet: note it in the
  Backlog for the sibling.
- A `Probe` for podinfo (`http_2xx` on `podinfo.acme:9898`, the Service
  Flagger routes to the primary) and an alert on `probe_success == 0`, both
  under `apps/local/acme/` beside the app.

### Not here

Probing through the Gateway: its Service name has a hash
(`envoy-gateway-local-…`), and the route's health is in the Envoy metrics
(observability 05). Sending the alert anywhere is observability 07.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `probe_success` is 1 for podinfo; no alert fires; `make test` passes.
- [x] #2 Broken through Git (a NetworkPolicy blocking podinfo-primary), the alert fires and `make test` fails; after the revert both recover.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Filed from the Backlog item "Nothing checks that podinfo answers
between rollouts".

2026-12-21 — Done (`8d228ab`). Blackbox exporter 12.1.1 in `monitoring`;
`Probe` `podinfo` and alert `PodinfoUnreachable` in `apps/local/acme/`.
`probe_success{job="probe/acme/podinfo"}` was 1, the rule loaded and
inactive, `make test` passed. Broken through Git (`3252227`, a NetworkPolicy
denying all ingress to `podinfo-primary`: the pods stayed ready, the Gateway
answered `000`), `make test` failed with "alert PodinfoUnreachable is firing
(job=probe/acme/podinfo, namespace=acme)". After the revert (`21f6d42`) the
Gateway answered 200 and `make test` passed again.

---
<!-- COMMENTS:END -->
