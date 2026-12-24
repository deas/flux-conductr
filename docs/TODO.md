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
- [x] Turning Kyverno off on a running cluster leaves its webhooks and CRDs
      behind (harmless for ordinary objects; a rebuild has none). Fix built:
      its namespace is no longer pruned, so the uninstall hooks run; CRDs
      stay by design. Proven by a removal probe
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
      is not Ready (the Baseline does not check image automation). Decided
      2026-12-24 ([ADR 0004](./adr/0004-main-only-branch-per-app-stages.md)):
      automation runs only on Gitea
      ([promotion-gitops 10](./plans/promotion-gitops/issues/10-image-automation-gitea-only.md)).
- [ ] The podinfo promotion provider is Gitea-only too (a `GiteaTag` naming
      the in-cluster Gitea). Nothing shows it breaks the Baseline with
      `GIT_SERVER=github`; check when a cluster reads GitHub.
- [ ] A second cluster that reads a Gate branch (`stage/cluster-prod`),
      the sibling's promotion model the Flux way: considered in ADR 0004
      and left for a Plan of its own.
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

- [x] Istio, Kiali and Zipkin are deleted: why, and what would bring a mesh
      back, is [ADR 0003](./adr/0003-no-service-mesh.md).
- [x] Tracing is shared with `argocd-conductr`: it decided Tempo and the
      upstream OpenTelemetry Collector, no Aspire dashboard (its
      [observability 04](https://github.com/deas/argocd-conductr/blob/wip/docs/plans/observability/issues/04-tracing-otel.md),
      2026-12-22); [observability 06](./plans/observability/issues/06-tracing-tempo-otel.md)
      ports it at its versions once it pins them.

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

- waiting on promotion-gitops
  [11](./plans/promotion-gitops/issues/11-main-only-long-lived-branch.md):
  the go-ahead for its cold rebuild; then `git push origin main`, delete
  `wip` (once argocd-conductr's `shared-pins` reads `main`), delete
  `origin/update-flux`, tag `origin/local` as `archive/local` and delete it

Ready for an agent: promotion-gitops
[09 promotion tags](./plans/promotion-gitops/issues/09-promotion-tags.md),
[10 image automation only on Gitea](./plans/promotion-gitops/issues/10-image-automation-gitea-only.md),
then [11 `main` is the only long-lived branch](./plans/promotion-gitops/issues/11-main-only-long-lived-branch.md)
(ADR 0004; 06, OCI artifacts, is `wontfix`);
trials [01 Crossplane spike](./plans/trials/issues/01-crossplane-providers.md).
In progress: trials [03 Tetragon](./plans/trials/issues/03-tetragon-runtime-security.md) (at the sibling's chart 1.8.0).
