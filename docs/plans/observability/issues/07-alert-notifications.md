# 07 — Alert notifications without an account

Status: needs-triage
Blocked by: none

Alerts reach nobody. Alertmanager has no receiver, and Flux's `Alert` and
`Provider` are off; the only route,
`infrastructure/lib/config/monitoring/alertmanagerconfig-global.yaml`, goes to
Slack, which needs a webhook (an account). The README's goal "Fail early and
loud (notifications)" is not met on a fresh clone.

## Options (none needs an account)

- **Flux → Gitea commit status:** a notification-controller `Provider` of
  type `gitea` and an `Alert` on the Kustomizations: every sync result shows
  as a commit status on the Tracked Branch in Gitea. Needs a Gitea token
  (OpenTofu creates it, like the Receiver's). With `GIT_SERVER=github` the
  `github` provider needs a token: an Out-of-git Input, or off.
- **Alertmanager → an in-cluster webhook:** the sibling runs its own
  `monitoring-webhook` app with an `AlertmanagerConfig` receiver
  (`argocd-conductr/apps/infra/monitoring-webhook`). Align with it, or use
  a minimal sink, so firing alerts are visible beyond Prometheus' UI.
- Slack stays an Experiment for whoever has a webhook.

The comment in `infrastructure/lib/config/monitoring/kustomization.yaml`
about a CRD dry-run failure for `AlertmanagerConfig` is probably stale: the
file is under `infra-configs`, which waits for the controllers. Check it.

## Acceptance

- [ ] A failing sync shows as a failed commit status in Gitea.
- [ ] A firing alert (e.g. a temporary always-firing rule) reaches the chosen
      receiver; `Watchdog` does not spam it.
- [ ] Core on a fresh clone without any account; `make test` passes.

## Comments

2026-12-21 — Filed from the observability review.
