# 09 — Alert when podinfo stops answering (the Baseline catches it)

Status: claimed @claude
Blocked by: none

While observability 05's L7 policy broke podinfo for 10 minutes, `make test`
stayed green: the Baseline fails on any firing alert but Watchdog, and no
alert covered an app that does not answer. The canary checks
(promotion-gitops 07) only run during a rollout.

## What to do

- The blackbox exporter (`prometheus-community/prometheus-blackbox-exporter`,
  exact version) in `monitoring`. `argocd-conductr` has values for it but
  does not deploy it, so it is not a Shared Component yet: note it in the
  Backlog for the sibling.
- A `Probe` for podinfo (`http_2xx` on `podinfo.acme:9898`, the Service
  Flagger routes to the primary) and an alert on `probe_success == 0`, both
  under `apps/local/acme/` beside the app.

## Acceptance

- [ ] `probe_success` is 1 for podinfo; no alert fires; `make test` passes.
- [ ] Broken through Git (e.g. podinfo scaled to zero replicas), the alert
      fires and `make test` fails; after the revert both recover.

## Not here

Probing through the Gateway: its Service name has a hash
(`envoy-gateway-local-…`), and the route's health is in the Envoy metrics
(observability 05). Sending the alert anywhere is observability 07.

## Comments

2026-12-21 — Filed from the Backlog item "Nothing checks that podinfo answers
between rollouts".
