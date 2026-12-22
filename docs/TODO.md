# Backlog

Loose ends that are not Tickets yet, and the Tickets that wait on a human.
A human closes an item: deletes it, or turns it into a Ticket under
[`plans/`](./plans) and links it here until it is done. See
[`agents/issue-tracker.md`](./agents/issue-tracker.md).

## Loose ends

From the baseline Plan ([`plans/baseline`](./plans/baseline), 2026-12-21):

- [x] The podinfo canary has metric checks
      ([promotion-gitops 07](./plans/promotion-gitops/issues/07-canary-metric-checks.md)).
- [x] An alert fires when podinfo stops answering, so the Baseline catches it
      ([observability 09](./plans/observability/issues/09-podinfo-reachability.md)).
- [ ] Turning Kyverno off on a running cluster leaves its webhooks and CRDs
      behind (harmless for ordinary objects; a rebuild has none). Fix built:
      its namespace is no longer pruned, so the uninstall hooks run; CRDs
      stay by design. Needs a removal probe
      ([auth-security 04](./plans/auth-security/issues/04-kyverno-on-every-rebuild.md)).
- [x] `main` gets `wip` as one squashed commit with its Tracked Branch
      switched, like the sibling; the real `main` still waits for a human
      ([promotion-gitops 08](./plans/promotion-gitops/issues/08-release-to-main.md)).
- [x] Stages without Kargo: podinfo in test from every commit, in prod from
      the newest release tag, `tools/promote` the gate; a Trial
      ([promotion-gitops 05](./plans/promotion-gitops/issues/05-stage-propagation-tags.md)).
- [x] Firing alerts reach an in-cluster sink (no account), Watchdog does not
      ([observability 07](./plans/observability/issues/07-alert-notifications.md)).
- [ ] Offer the alert sink to `argocd-conductr` (its observability 03, the
      `monitoring-webhook` bound to `cluster-admin`): a Ticket there.
- [ ] The blackbox exporter (chart 12.1.1) runs here, not in
      `argocd-conductr`, which only has values for it: a Ticket there makes
      it a Shared Component.
- [ ] With `GIT_SERVER=github`, image automation has no write access (OpenTofu
      creates `gitea-auth` for Gitea only), so `ImageUpdateAutomation/podinfo`
      is not Ready and the Baseline is not met. A deploy key Secret, or
      automation off for GitHub?
- [x] Every `make -C tf apply` upgraded the Flux Operator release in place
      (Flux records it as `0.65.0+<digest>`, OpenTofu pins `0.65.0`):
      `tf/main.tf` now ignores the version after bootstrap; Flux upgrades it.
- [x] A Flux UI to replace the retired Weave GitOps: the Flux Operator
      0.65.0 already serves its [web UI](https://fluxoperator.dev/web-ui/)
      (chart default `web.enabled: true`, `svc/flux-operator` port 9080).
      Routed as the Gateway's `flux` listener (port 9080), as shipped: no
      login, read-only (the user's choice, 2026-12-22; login via Gitea OIDC
      would need a baseURL known before the Gateway's IP is).
- [ ] Terraform CRs (`modules/hello`, `modules/datadog`) come back only on
      [tofu-controller](https://github.com/flux-iac/tofu-controller).
- [ ] `argocd-conductr`: its Backlog asks to verify the registry-cache example
      on containerd 2.x. Here `registry_mirrors` (containerd `hosts.toml`
      mounted into the node) is verified on kind v1.36.4: all four caches
      served the node's pulls. Port it there?
- [ ] `argocd-conductr`'s trials 05 (Flux spike) asks "two-flavor repo, or
      a sibling flux-conductr again": answered by
      [ADR 0001](./adr/0001-own-repo-not-a-flux-flavor.md).

- [ ] Istio, Kiali and Zipkin are deleted (1.17, off, superseded by Cilium,
      Hubble and Envoy Gateway; the sibling has none). Should a Ticket need
      mesh identity (mTLS, L7 authz), east-west traffic control or tracing
      without instrumenting apps, that is a new Trial, e.g. Istio
      ambient beside Cilium, plus OpenTelemetry and Tempo for traces.
      Kiali's HTTP view is [observability 05](./plans/observability/issues/05-http-metrics.md);
      tracing is [observability 06](./plans/observability/issues/06-tracing-tempo-otel.md).
- [ ] Tracing is shared with `argocd-conductr`'s
      [observability 04](https://github.com/deas/argocd-conductr/blob/wip/docs/plans/observability/issues/04-tracing-otel.md):
      decide Tempo (a Shared Component then) vs the Aspire dashboard
      together, and move [observability 06](./plans/observability/issues/06-tracing-tempo-otel.md)
      and 04 as one.

Cold starts and images:

- [ ] Rebuild a cluster from cached images: remove everything Flux installed
      but keep the kind node, so the next sync pulls nothing.
- [ ] Try kind's [local registry](https://kind.sigs.k8s.io/docs/user/local-registry/)
      (`make -C tf run-registry`) and `kind load` for images we build ourselves.

## Tickets waiting on a human

Triaged on 2026-12-21, decided on 2026-12-22; each Ticket holds its own
status and decisions.

- `ready-for-human`, waiting on argocd-conductr: observability
  [06 tracing with Tempo](./plans/observability/issues/06-tracing-tempo-otel.md) (its 04),
  [08 logs](./plans/observability/issues/08-logs-pipeline.md) (its 06)
- `needs-triage`, after argocd-conductr's sync-rehearsal Plan: ci-testing
  [04 Sync Rehearsal](./plans/ci-testing/issues/04-sync-rehearsal.md)
  (its nightly cold rebuild: revisit after its two-week trial)

Ready for an agent: promotion-gitops
[06 stage propagation with OCI artifacts](./plans/promotion-gitops/issues/06-stage-propagation-oci.md)
(05, with tags, is done; 06 ends by comparing the two for the ADR);
trials [01 Crossplane spike](./plans/trials/issues/01-crossplane-providers.md).
In progress: trials [03 Tetragon](./plans/trials/issues/03-tetragon-runtime-security.md) (at the sibling's chart 1.8.0).
