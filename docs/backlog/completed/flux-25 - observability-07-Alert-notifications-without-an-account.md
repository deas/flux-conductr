---
id: FLUX-25
title: 'observability 07: Alert notifications without an account'
status: done
assignee: []
created_date: '2027-01-01T12:30:52Z'
updated_date: '2027-01-01T12:30:55Z'
field_updated_at:
  content: '2027-01-01T12:30:55.701Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 25000
workflow_history:
  - at: '2027-01-01T12:30:52Z'
    status: done
  - at: '2027-01-01T12:30:55Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Alerts reach nobody. Alertmanager has no receiver, and Flux's `Alert` and
`Provider` are off; the only route,
`apps/infra/monitoring/alertmanagerconfig-global.yaml`, goes to
Slack, which needs a webhook (an account). The README's goal "Fail early and
loud (notifications)" is not met on a fresh clone.

### Options (none needs an account)

- **Flux → Gitea commit status:** a notification-controller `Provider` of
  type `gitea` and an `Alert` on the Kustomizations: every sync result shows
  as a commit status on the Tracked Branch in Gitea. Needs a Gitea token
  (OpenTofu creates it, like the Receiver's). With `GIT_SERVER=github` the
  `github` provider needs a token: an Out-of-git Input, or off.
- **Alertmanager → an in-cluster webhook:** the sibling runs its own
  `monitoring-webhook` app with an `AlertmanagerConfig` receiver
  (`argocd-conductr/apps/infra/monitoring-webhook`). Align with it, or use
  a minimal sink, so firing alerts are visible beyond Prometheus' UI.
- Slack stays a Trial for whoever has a webhook.

The comment in `apps/infra/monitoring/kustomization.yaml`
about a CRD dry-run failure for `AlertmanagerConfig` is probably stale: the
file is under `infra-monitoring`, which waits for `infra-observability`.
Check it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A failing sync shows as a failed commit status in Gitea.
- [x] #2 A firing alert (e.g. a temporary always-firing rule) reaches the chosen receiver; `Watchdog` does not spam it.
- [x] #3 Core on a fresh clone without any account; `make test` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:55Z

---

2026-12-21 — Filed from the observability review.

2026-12-21 — Flux → Gitea commit status done (`fa89e19`, `61dead2`):
- `envs/local/flux-system/alert-gitea-status.yaml`: `Provider` type
  `gitea` and an `Alert` on every Kustomization, `eventSeverity: info`, so
  success posts too. Each Kustomization is its own status context
  (`kustomization/<name>/<provider uid>`).
- `tools/gitea status-token` creates a Gitea token (`write:repository`) and
  the Secret `flux-system/flux-commit-status`, once; OpenTofu runs it after
  the push (`terraform_data.gitea_status_token`). Gitea shows a token only
  when it is made, so a missing Secret means a new token.
- `tools/gitea` now turns Actions off for the repo: Gitea picked up
  `.github/workflows/`, and with no runner `test / manifests` stayed pending
  on every commit, so the combined state never went green.
- Evidence, through Git: after the push all four Kustomizations showed
  `success` on Gitea's `wip`. `536fe55` (a ConfigMap with an invalid name)
  turned `kustomization/apps` to `failure` ("reconciliation failed") while
  the other three stayed `success`; the revert `24e2986` brought it back to
  `success`. After `make -C tf apply` ran the token step through OpenTofu,
  the combined state of `wip` was `success` with exactly Flux's 4 statuses.
  `Provider` and `Alert` have no status in v1, so they do not touch the
  Baseline. With `GIT_SERVER=github` the Provider points at a Gitea that is
  not there: events fail in notification-controller's log, nothing else.
- Not checked: the `AlertmanagerConfig` CRD timing comment (it belongs with
  the receiver).

Still open, for a human: the Alertmanager receiver. The sibling's
`monitoring-webhook` is a babashka server bound to `cluster-admin` and is
off there too (its observability 03), so it is no model to copy as is.
Options: a minimal in-cluster sink (an echo server whose log shows alerts),
Grafana's alert list as "the place to look", or decide it with the
sibling. Found on the way: every `make -C tf apply` re-upgrades the Flux
Operator release in place, because Flux reinstalls it as
`0.65.0+<digest>` and OpenTofu wants `0.65.0` (harmless, a standing diff).
2026-12-22 — Decision: the receiver is a minimal in-cluster sink: a small webhook server whose log shows the firing alerts, with no account and no cluster-wide rights. Offer it to the sibling (its observability 03) as the shared answer. `Watchdog` goes to a null route, not the sink.
2026-12-22 — Done (`537ce79`, `40b44ff`; probe `cb61725`/`fb16166`):
- `apps/infra/monitoring/alert-sink.yaml`: `mendhak/http-https-echo:44`,
  no service account token, non-root, read-only root, TCP readiness check
  (an HTTP one fills the log). `kubectl -n monitoring logs deploy/alert-sink`
  shows each Alertmanager message as JSON.
- `alertmanagerconfig-sink.yaml`: the operator puts this route ahead of the
  chart's `Watchdog` -> `null` route, with `continue: true`, so the route
  itself leaves out `Watchdog|InfoInhibitor`. Alertmanager's generated config
  shows exactly that.
- The CRD timing comment was stale: `infra-monitoring` waits for
  `infra-observability`; the `AlertmanagerConfig` applied first time.
- Evidence, through Git: an always-firing `PrometheusRule` reached the sink
  as `AlertSinkProbe` (Alertmanager: `AlertSinkProbe -> alert-sink`,
  `Watchdog -> null`); its revert sent "resolved". Real alerts from a host
  overload (`etcdHighCommitDurations`, `NodeMemoryMajorPagesFaults`) arrived
  too. No Watchdog message reached the sink. On kind no control-plane
  alerts fire, so the sink stays quiet. `make test` passed (272 s).
- Not done: a cold rebuild; the sink is part of `infra-monitoring`, which
  needs no account. Offering it to the sibling is a Backlog item.

---
<!-- COMMENTS:END -->
