# Baseline

flux-conductr reaches the [Baseline](../../../CONTEXT.md) on a fresh clone,
close to `argocd-conductr`: recent, reasonable and healthy. Decided in a
grilling session on 2026-12-21; see [ADR 0001](../../adr/0001-own-repo-not-a-flux-flavor.md)
and [ADR 0002](../../adr/0002-flux-operator-instead-of-bootstrap.md).

## Decisions

- Baseline as in `CONTEXT.md`; no cloud account is an Out-of-git Input.
- Core Components: Flux (Flux Operator), Cilium, SOPS, kube-prometheus-stack,
  metrics-server and the Flux monitoring config, Envoy Gateway, Flagger, Gitea,
  podinfo (`acme`) with image automation. Everything else is off until a
  claimed Ticket backs it.
- Latest stable release, exact pin, everywhere (charts, `.tool-versions`,
  kind node image, Flux). Shared Components carry `argocd-conductr`'s exact
  version; a bump in one repo files a Ticket in the other. Upgrades are a
  human's call, not automated. The one range: podinfo's image policy.
- Gitea is the default Git Server (`GIT_SERVER=github|gitea|<url>`), with
  `argocd-conductr`'s `tools/gitea`, `gitops-push`, `gitops-switch` reused
  where they are not Argo CD specific, and a Flux `Receiver` as push hook.
- LoadBalancer IPs from cloud-provider-kind on the host; UIs through
  `HTTPRoute`s on the Envoy Gateway. MetalLB goes; the coredns module stays
  optional with a pinned ref.
- `make test` is the Baseline check: `argocd-conductr`'s Go suite, ported to
  Flux objects.
- mise is the only tool manager; the nix flake goes; the Makefile stays.
- Delete what never worked (`clusters/production`, `apps/production`, root
  key copies, placeholder sources, `e2e` workflow, `google-secrets` block)
  and dead upstreams (`lib/ww-gitops`, `lib/tf-controller`). Keep other off
  parts in `lib/`, not upgraded; their sources leave the default set.
- Image automation writes to the Tracked Branch `wip` on the Git Server;
  `gitops_branch` goes.

Tickets 01, 02, 04, 05 and 06 need the live cluster: Main checkout, not a
Lane. 03, 07 and 08 are mostly static.
