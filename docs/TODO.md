# Backlog

> **Frozen on 2027-01-01.** Tickets are in [`backlog/`](./backlog), and nothing
> is added here. When someone picks up an item below, it becomes a Ticket and
> leaves this file: see [`agents/issue-tracker.md`](./agents/issue-tracker.md).
> `backlog task list -s needs-human --plain` lists the Tickets that wait on a
> human.

## Loose ends

From the baseline Plan ([`plans/baseline`](./plans/baseline), 2026-12-21):

- [x] The podinfo canary has metric checks
      (promotion-gitops 07, Ticket FLUX-34).
- [x] An alert fires when podinfo stops answering, so the Baseline catches it
      (observability 09, Ticket FLUX-27).
- [x] Turning Kyverno off on a running cluster leaves its webhooks and CRDs
      behind (harmless for ordinary objects; a rebuild has none). Fix built:
      its namespace is no longer pruned, so the uninstall hooks run; CRDs
      stay by design. Proven by a removal probe
      (auth-security 04, Ticket FLUX-4).
- [x] `main` gets `wip` as one squashed commit with its Tracked Branch
      switched, like the sibling; the real `main` still waits for a human
      (promotion-gitops 08, Ticket FLUX-35).
- [x] Stages without Kargo: podinfo in test from every commit, in prod from
      the newest release tag, `tools/promote` the gate; a Trial
      (promotion-gitops 05, Ticket FLUX-32).
- [x] Firing alerts reach an in-cluster sink (no account), Watchdog does not
      (observability 07, Ticket FLUX-25).
- [ ] Offer the alert sink to `argocd-conductr` (its observability 03, the
      `monitoring-webhook` bound to `cluster-admin`): a Ticket there.
- [ ] The blackbox exporter (chart 12.1.1) runs here, not in
      `argocd-conductr`, which only has values for it: a Ticket there makes
      it a Shared Component.
- [x] With `GIT_SERVER=github`, image automation has no write access (OpenTofu
      creates `gitea-auth` for Gitea only), so `ImageUpdateAutomation/podinfo`
      is not Ready (the Baseline does not check image automation). Decided
      2026-12-24 ([ADR 0004](./adr/0004-main-only-branch-per-app-stages.md)):
      automation runs only on Gitea
      (promotion-gitops 10, Ticket FLUX-37,
      built; on the cluster with Ticket 11's rebuild).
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
      observability 04, Ticket ARGO-33 there,
      2026-12-22); observability 06, Ticket FLUX-24
      ports it at its versions once it pins them.

Cold starts and images:

- [ ] Rebuild a cluster from cached images: remove everything Flux installed
      but keep the kind node, so the next sync pulls nothing.
- [ ] Try kind's [local registry](https://kind.sigs.k8s.io/docs/user/local-registry/)
      (`make -C tf run-registry`) and `kind load` for images we build ourselves.
