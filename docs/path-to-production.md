# The path to production

How a change gets from your checkout to production, and what is still a
stand-in. The steps are in [`workflow.md`](./workflow.md); why it works this
way is [ADR 0004](./adr/0004-main-only-branch-per-app-stages.md).

## What "production" means here

There is no production cluster. One kind cluster runs everything, and
podinfo's **prod Stage**, the namespace `podinfo-prod` on that cluster, stands
in for production. Only podinfo has Stages; the platform itself (Cilium,
Gitea, monitoring, …) has none, and every commit reaches it directly.

`argocd-conductr` does this differently: there a second cluster holds the prod
Stage, control plane included. The Flux way to that, a cluster that reads a
Gate branch, is considered in ADR 0004 and left for a Plan of its own.

## How a change gets there

1. **Commit** on `main` or a short-lived branch.
2. **`make gitea-push`** runs the Sync Rehearsal, then pushes to the
   in-cluster Gitea. Flux syncs within seconds; `podinfo-test` runs the commit.
3. **The cluster verifies it.** `make test` checks the Baseline.
4. **A promotion tags it.** `tools/promote podinfo <version>` puts
   `v<version>+podinfo` on the commit test runs, and refuses one test does not
   run Ready. Prod follows the newest such tag within a minute or so.
   Promoting an earlier commit under a new version is the rollback.

Tetragon's policies for prod come from the Tracked Branch, not the tag, so a
rollback keeps them.

The **Release**, `git push origin main`, is a separate step. The cluster reads
its own Gitea, so a promotion does not wait for it: GitHub gets what the
cluster ran, and a fresh clone starts from it.

## What changes beyond kind

- **A Git Server that outlives the cluster.** Gitea's repo and its promotion
  tags live on the cluster, so a rebuild resets them. The promotion provider
  is a `GiteaTag` on that Gitea; on GitHub it would be a `GitHubTag`.
- **A cluster of its own**, so the platform is promoted too, not only an app.
- **Its own SOPS key**, for the secrets it would need. Nothing enabled here is
  encrypted.
- **A real load balancer and DNS.** The Gateway's IP comes from
  cloud-provider-kind on the host.
- **Pinned artifacts.** Chart versions are pinned in git and the tag pins the
  commit. Images are pinned by tag, not digest.
- **No throwaway credentials.** Gitea's admin login is the chart's default,
  and the Flux UI has no login.
- **Somewhere for alerts to go.** They end in an in-cluster sink.

## What isn't done yet

- The Stages are a Trial
  ([promotion-gitops 05](./plans/promotion-gitops/issues/05-stage-propagation-tags.md)).
- Nobody has checked what the promotion provider does on a cluster that reads
  GitHub ([Backlog](./TODO.md)).
- A second cluster behind a Gate has no Plan ([Backlog](./TODO.md)).
