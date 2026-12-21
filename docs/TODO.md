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
- [ ] The blackbox exporter (chart 12.1.1) runs here, not in
      `argocd-conductr`, which only has values for it: a Ticket there makes
      it a Shared Component.
- [ ] With `GIT_SERVER=github`, image automation has no write access (OpenTofu
      creates `gitea-auth` for Gitea only), so `ImageUpdateAutomation/podinfo`
      is not Ready and the Baseline is not met. A deploy key Secret, or
      automation off for GitHub?
- [ ] Every `make -C tf apply` upgrades the Flux Operator release in place:
      Flux reinstalls it as `0.65.0+<digest>`, OpenTofu pins `0.65.0`. No
      harm, but a standing diff (e.g. `ignore_changes`, or let OpenTofu stop
      managing it once Flux has).
- [ ] A Flux UI to replace the retired Weave GitOps: the Flux Operator
      0.65.0 already serves its [web UI](https://fluxoperator.dev/web-ui/)
      (chart default `web.enabled: true`, `svc/flux-operator` port 9080).
      Routing it is one Gateway listener and one `HTTPRoute`; decide on
      access first (it has no auth by default).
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

Status `needs-triage` on 2026-12-21; each Ticket holds its own status and
decisions.

- auth-security: [01 key management](./plans/auth-security/issues/01-key-management.md),
  [02 wipe encrypted secrets](./plans/auth-security/issues/02-wipe-encrypted-secrets.md),
  [03 Kyverno](./plans/auth-security/issues/03-kyverno.md)
- ci-testing: [01 kind-based e2e](./plans/ci-testing/issues/01-kind-based-e2e.md),
  [02 GHA quality gates](./plans/ci-testing/issues/02-gha-quality-gates.md),
  [03 validate SOPS secrets](./plans/ci-testing/issues/03-validate-sops-secrets.md) (fixed by baseline 03)
- trials: [01 Crossplane providers](./plans/trials/issues/01-crossplane-providers.md),
  [02 manage GitHub](./plans/trials/issues/02-manage-github.md)
- networking: [01 external (M)DNS](./plans/networking/issues/01-external-mdns.md),
  [02 host access](./plans/networking/issues/02-host-access-secrets-auth.md)
- observability: [07 alert notifications](./plans/observability/issues/07-alert-notifications.md),
  [08 logs](./plans/observability/issues/08-logs-pipeline.md) (with the sibling's observability 06),
  [06 tracing with Tempo](./plans/observability/issues/06-tracing-tempo-otel.md) (`ready-for-human`, with the sibling's 04)
- promotion-gitops: [01 Flagger demo](./plans/promotion-gitops/issues/01-flagger-demo.md) (canary part: baseline 06),
  [02 tf plan ChatOps](./plans/promotion-gitops/issues/02-tf-plan-chatops.md),
  [05 stage propagation with tags](./plans/promotion-gitops/issues/05-stage-propagation-tags.md) (Flux-native, in place of the sibling's Kargo),
  [06 stage propagation with OCI artifacts](./plans/promotion-gitops/issues/06-stage-propagation-oci.md)
- tooling-dx: [02 naming](./plans/tooling-dx/issues/02-naming.md),
  [03 fix flux-destroy](./plans/tooling-dx/issues/03-fix-flux-destroy.md) (the target is gone with ADR 0002),
  [04 DRY](./plans/tooling-dx/issues/04-dry.md)
