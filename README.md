<a id="readme-top"></a>

<br />
<div align="center">

<h3 align="center">Flux Conductr - GitOps Everything 🧪</h3>

  <p align="center">
    <br />
    <a href="https://github.com/deas/flux-conductr/issues/new?labels=bug">Report Bug</a>
    ·
    <a href="https://github.com/deas/flux-conductr/issues/new?labels=enhancement">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li><a href="#about-the-project">About The Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#usage">Usage</a></li>
        <li><a href="#secrets">Secrets</a></li>
        <li><a href="#local-endpoints">Local Endpoints</a></li>
        <li><a href="#validation--ci">Validation / CI</a></li>
      </ul>
    </li>
    <li><a href="#plans">Plans</a></li>
    <li><a href="#known-issues">Known Issues</a></li>
    <li><a href="#references">References</a></li>
    <li><a href="#license">License</a></li>
  </ol>
</details>

## About The Project

The primary goal of this project is to exercise and experiment with [flux](https://fluxcd.io/) based [GitOps](https://gitops.tech) deployment covering the cycle - up to production via promotion, if you want to. Experimentation and production do not have to conflict.

The change process starts at localhost. Hence, we consider localhost experience (`kind` and maybe `k3s` soon) very important. That aim is reflected by the way we expose services locally. There is another strong emphasis on fast feedback. We want things to be available quickly. That includes issues surfacing. Hence, we deeply care about observability.

Many elements should be useful in CI context. Most things however, should play nice on productive environments as well.

This repo is mostly based on [flux2-kustomize-helm-example](https://github.com/fluxcd/flux2-kustomize-helm-example). The docs over there should still be pretty accurate. Its sibling project [argocd-conductr](https://github.com/deas/argocd-conductr) does the same with Argo CD.

### Goals

Speed and security come first; stability follows from them.

- Fast feedback: a short cycle from localhost to production 🚀 (the primary goal)
- Security: never traded for speed
- Stability: small changes and fast recovery, not slowing down
- Observability, serving all three: fail early and loud (notifications), and see what security needs to see
- Simplicity
- Composability

### How it works

1. **Bring up.** `make cluster-up` has OpenTofu create a single-node `kind`
   cluster, install Cilium, the Flux Operator and Gitea, push the current
   branch to Gitea and apply the `FluxInstance`. From there Flux deploys
   everything from git, itself included: `envs/local` → one Flux
   `Kustomization` per component and app.

   <details>
   <summary>Recording: from nothing to the Baseline in 6 minutes</summary>

   `make cluster-up`, Flux's objects settling, `make test`. Played at 6×:
   just under 6 minutes in real time, with images from local pull-through
   caches. The output of `make cluster-up` is cut to its progress lines.

   ![A cold bring-up: the cluster is created, Flux deploys everything, the Baseline holds](./assets/bring-up.gif)

   </details>

2. **Change.** Edit, commit, `make gitea-push`. It first runs the **Sync
   Rehearsal**: it renders what Flux would deploy and applies it to a
   throwaway API server, and refuses a commit that would not sync. Then it
   pushes; Gitea's push hook makes Flux
   sync within seconds, and Flux posts the result back as a commit status.

   <details open>
   <summary>Recording: a change on the cluster 7 seconds after the push</summary>

   podinfo's message: edit, commit, `make gitea-push`, `make test`. Played at
   2×: just under 2 minutes in real time, most of it the Sync Rehearsal and
   `make test`. The output of `make gitea-push` is cut to its progress lines.

   ![The Change loop: edit, commit, push, the cluster follows, the Baseline holds](./assets/change-loop.gif)

   </details>

   <details>
   <summary>Recording: a commit that would not sync never leaves the checkout</summary>

   `replicas: "2"`, a quoted number: kustomize accepts it, the Sync Rehearsal
   does not, and names the Flux object, the manifest and the field. Played in
   real time, 56 seconds. The output of `make gitea-push` is cut to its
   progress lines and the report.

   ![A refused push: the Sync Rehearsal names the bad field, the cluster is untouched](./assets/refused-push.gif)

   </details>

3. **Check.** `make test` checks the **Baseline**: every Flux object Ready,
   and no alert firing except `Watchdog`.
4. **Promote** (a Trial). `tools/promote` tags what podinfo's test stage
   runs; prod follows the newest promotion tag.
   [The path to production](./docs/path-to-production.md) explains what prod
   stands in for, and what isn't there yet.

   <details>
   <summary>Recording: podinfo promoted to prod, and rolled back (a Trial)</summary>

   A new commit reaches test, `tools/promote` tags it and prod follows; tagging
   the commit before brings prod back. Played at 3×: 2¼ minutes in real time,
   on a cluster that was already up.

   ![A promotion from podinfo's test stage to prod, and its rollback](./assets/promotion.gif)

   </details>

CI runs the static checks on GitHub (formatting, lint, manifest validation,
unit tests, the Sync Rehearsal); the loops are in [`docs/workflow.md`](./docs/workflow.md).

**Observability** is kube-prometheus-stack (Prometheus, Alertmanager,
Grafana) and metrics-server; components bring their own ServiceMonitors,
alert rules and dashboards. A firing alert fails the Baseline: that is how a
change that syncs but breaks something gets caught. Alerts leave
Alertmanager for an in-cluster sink, so no account is needed.

**Security**:

- Secrets: nothing enabled is encrypted, and the cluster needs no key
  ([Secrets](#secrets)).
- Admission: Kyverno policies guard `acme` and the demo tenant (a Trial);
  `make validate` runs the Deny policies before a push, in CI too.
- Runtime: Tetragon watches podinfo's stages (a Trial).
- Gitea's admin credentials are the chart's defaults: a local throwaway,
  fine for `kind` only.

### Features

The `local` cluster (`envs/local`) is the one that is actively maintained. A fresh clone reaches the **Baseline** (see [`CONTEXT.md`](./CONTEXT.md)) without any cloud account: every Flux `Kustomization`, `HelmRelease` and source `Ready`, no alert firing but `Watchdog`. `make test` checks it.

Its **Core Components**:

- Flux, installed and upgraded by the [Flux Operator](https://fluxcd.control-plane.io/operator/) from a `FluxInstance` in git ([ADR 0002](./docs/adr/0002-flux-operator-instead-of-bootstrap.md))
- Gitea, the in-cluster Git Server Flux syncs from by default, with a push hook (Flux `Receiver`); Flux posts each sync result back to it as a commit status, so a failing commit is marked red
- Cilium (CNI, kube-proxy replacement, Hubble UI). OpenTofu installs it at bootstrap, then Flux takes it over.
- Envoy Gateway: the cluster's one Gateway, its LoadBalancer IP from [cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind) on the host
- Kube-Prometheus (Prometheus, Alertmanager, Grafana) with the Flux metrics (kube-state-metrics) and dashboards, and the Gateway's per-route metrics
- An alert sink: Alertmanager sends every firing alert except `Watchdog` to a small in-cluster echo server, so `kubectl -n monitoring logs deploy/alert-sink` shows them, firing and resolved, without any account
- Blackbox exporter: probes podinfo, so an app that stops answering fires an alert and fails the Baseline
- Metrics Server
- Flagger: the sample app podinfo (namespace `acme`) rolls out as a canary through the Gateway, promoted only if its success rate and latency hold under a load test
- Image Reflector/Image Automation: new podinfo tags are committed to the Git Server, then deployed
- SOPS secrets (gpg), for parts that need them
- The Flux Operator's web UI behind the Gateway: no login, read-only

Its **Trials** come up with every cold rebuild too, and the cluster reaches the Baseline without them:

- Kyverno (v1.20, CEL policies, [auth-security 03](./docs/plans/auth-security/issues/03-kyverno.md), [04](./docs/plans/auth-security/issues/04-kyverno-on-every-rebuild.md)): namespaces labelled `flux-conductr.dev/guarded` (`acme`, `tenant-demo`) run only pinned images from an allow-list, signed podinfo releases, and pods with requests (added where missing). Namespaces labelled `flux-conductr.dev/tenant` get a default-deny NetworkPolicy and a ResourceQuota, and their Flux objects read only from the in-cluster Gitea, as their own service account. `make validate` checks the Deny policies before a push, on or off. The Baseline does not depend on it. Removing its Kustomizations keeps the `kyverno` namespace, so its uninstall hooks remove its webhooks; the empty namespace and its CRDs stay.
- Stages without Kargo ([promotion-gitops 05](./docs/plans/promotion-gitops/issues/05-stage-propagation-tags.md)): a second podinfo runs in `podinfo-test` from every commit, and in `podinfo-prod` from the newest promotion tag. `tools/promote podinfo 1.2.0` tags what test runs, only if test is Ready at it; `tools/promote podinfo 1.2.1 <a commit promoted before>` rolls back. The Flux Operator's Gitea tag provider and a `ResourceSet` make prod follow the tag.
- Tetragon (chart 1.8.0, [trials 03](./docs/plans/trials/issues/03-tetragon-runtime-security.md), at argocd-conductr's values): in `podinfo-test` and `podinfo-prod` it reports a shell or package manager starting, a write to `/etc/passwd`, `shadow`, `sudoers` or cron, and `setuid(0)`/`setgid(0)`; in `podinfo-test` a starting shell is killed. A match fires `TetragonPolicyMatched` for 10 minutes (to the alert sink, and the Baseline fails while it fires); Grafana's "Tetragon policies" dashboard shows matches and the agent's CPU and memory. Events: `kubectl -n kube-system logs ds/tetragon -c export-stdout`.

Cilium, kube-prometheus-stack, Metrics Server, Envoy Gateway, Gitea, Kyverno and the kind node image are **Shared Components**: they run at exactly the versions [argocd-conductr](https://github.com/deas/argocd-conductr) runs; its [`test/shared-components.yaml`](https://github.com/deas/argocd-conductr/blob/main/test/shared-components.yaml) lists where each pin sits, and its `shared-pins` target checks them.

Manifests exist for the following, but they are **off** and not upgraded until a Ticket brings them back (a **Trial**). Each has a folder under `apps/infra/` (or a commented entry in its `kustomization.yaml`). You turn one on by adding a Kustomization for it to `envs/local/infrastructure.yaml` and uncommenting its source in `apps/infra/sources/kustomization.yaml`:

- Knative (operator, Serving with Contour, Eventing): `apps/infra/knative`, `apps/infra/knative-contour`, `apps/infra/knative-config`
- Loki/Promtail, Kubernetes Event Exporter: `apps/infra/observability`
- Notifications via Slack (Flux `Alert`/`Provider` and Alertmanager): needs a Slack webhook. Without one, alerts go to the alert sink and sync results to Gitea ([observability 07](./docs/plans/observability/issues/07-alert-notifications.md)).
- External Secrets with AWS Secrets Manager, AWS Credentials Sync: need an AWS account
- Terraform resources (`modules/hello`, `modules/datadog`): need [tofu-controller](https://github.com/flux-iac/tofu-controller), the successor of the retired tf-controller
- Contour, CSI Secrets Store, Redis, Flamingo/Flux Subsystem for Argo and MetalLB (replaced by cloud-provider-kind)
- Crossplane, kept for learning: a spike Ticket ([trials 01](./docs/plans/trials/issues/01-crossplane-providers.md))

Beyond deployments, we feature:

- `mise` pinning every tool, locally and in CI
- `make` based tasks
- Github Actions integration

### Repository Layout

```
envs/local/                Flux entrypoint: one Kustomization per component and app
  flux-system/             The Flux Operator, the FluxInstance, the Git Server's Receiver
apps/
  infra/<component>/       Platform components (HelmReleases, sources, configs); off ones too
  apps/<app>/              Apps (podinfo with its canary; its image automation)
modules/                   Terraform modules for tofu-controller (off)
tf/                        OpenTofu bootstrap: kind + cilium + Flux Operator + Gitea + FluxInstance
test/                      The Baseline check (Go, `make test`)
tools/                     Git Server, port picking, keys, manifest validation
keys/                      Public ssh/gpg keys (private keys are generated here, gitignored)
docs/                      ADRs, Plans and Tickets, the Backlog (the terms in use are in CONTEXT.md)
```

On `local`, the Flux `Kustomization`s reconcile in this order:

1. `flux-system` (`envs/local`, created by the `FluxInstance`) creates the rest
2. `infra-sources` (`apps/infra/sources`)
3. `infra-gitea`, `infra-observability`, `infra-envoy-gateway`, `infra-flagger`
4. `infra-cilium`, `infra-metrics-server`, `infra-monitoring`, `infra-kyverno` and `infra-tetragon` (after observability), `infra-gateway` (after Envoy Gateway)
5. `infra-kyverno-policies` (after Kyverno); `apps-acme` (after Flagger, observability and the Gateway), then `apps-flux-system` (image automation, with Gitea as the Git Server only); `apps-tenant-demo` (after the policies); `apps-podinfo-test` and `apps-podinfo-promotion`; `apps-podinfo-tetragon-test` (after test and Tetragon), and `podinfo-prod-tetragon` with prod

`dependsOn` sets the order (`envs/local/infrastructure.yaml`, `envs/local/apps.yaml`), so a broken component holds back only itself and what depends on it. All of them decrypt SOPS secrets using the `sops-gpg` secret and substitute `${env}` via `postBuild` (`envs/local/kustomization.yaml`).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting Started

### Prerequisites

- `make`
- `docker` (for `kind`), with a rootful daemon
- `mise` (`make install-tools` installs everything pinned in [`.tool-versions`](./.tool-versions): OpenTofu, `kubectl`, Flux CLI, Go, `yq`, ...)
- `gpg` and `ssh-keygen` only for SOPS secrets of your own; `gh` only for GitHub as the Git Server

### Usage

The root [`Makefile`](./Makefile) is the entrypoint. Run `make` for the full list of targets. The **Clusters** section brings everything up from scratch via the OpenTofu module in [`./tf`](./tf), which it drives for you:

```sh
make cluster-up      # kind -> cilium -> Flux Operator -> Gitea -> FluxInstance
make cluster-urls    # the UIs behind the Gateway, with their logins
make test            # the Baseline check against the live cluster
make cluster-down    # tear the cluster back down, and forget its kube context
```

`cluster-up` reads [`tf/sample.tfvars`](./tf/sample.tfvars), which works as is: no keys, no cloud account. Local settings (registry mirrors, mounts, ...) go into the optional, gitignored `tf/terraform.tfvars`. If you want to see what a target will do before running it, dry-run it first: `make -n cluster-up`.

**The Git Server.** By default (`GIT_SERVER=gitea`) Flux syncs from Gitea inside the cluster: `cluster-up` installs it and pushes your current branch there before Flux starts, so Flux reads your local commits, not GitHub. The edit loop is commit, then `make gitea-push`, which refuses a commit its Sync Rehearsal fails (`REHEARSAL=skip` overrides; `cluster-up` checks the same way before it starts); Gitea's push hook makes Flux sync at once. Only committed work is pushed. Gitea's copy differs from your checkout in two ways, both made by the push (`tools/gitops-push`): the repo URLs are rewritten to Gitea's, and image automation is turned on (`make enable-image-automation`). Image automation runs only there ([ADR 0004](./docs/adr/0004-main-only-branch-per-app-stages.md)): it commits to that copy, the next `make gitea-push` overwrites its commits, and it writes them again. As committed, and so on GitHub, it is not deployed. `make cluster-up GIT_SERVER=github` syncs this public repo's `main` from GitHub instead, the Release, not your checkout; `GIT_SERVER=<url>` any other repo.

The branch Flux tracks is `spec.sync.ref` in [`envs/local/flux-system/flux-instance.yaml`](./envs/local/flux-system/flux-instance.yaml): always `main`, the only long-lived branch ([ADR 0004](./docs/adr/0004-main-only-branch-per-app-stages.md)). Every branch carries that setting; `make gitea-push` sends whichever branch you have checked out to Gitea as `main`, and `make test-unit` fails when a branch setting names another branch. The Release is `git push origin main`, once `make test` passed. Flux's own version is `spec.distribution.version` there: an upgrade is one edit.

**Images.** We want the lifecycle of things (create/destroy) to be fast, and pulling images slows it down. If your machine runs [pull-through caches](https://maelvls.dev/docker-proxy-registry-kind/) on the `kind` Docker network (`make -C tf run-registry-proxy` starts one `registry:2` per upstream), point the kind node at them with `registry_mirrors` in `tf/terraform.tfvars` (example in `tf/sample.tfvars`). OpenTofu writes a containerd `hosts.toml` per registry; containerd falls back to the upstream when a cache is down. Changing the mirrors recreates the cluster on its next apply. For images you build: the [local registry](https://kind.sigs.k8s.io/docs/user/local-registry/) (`make -C tf run-registry`) or `kind load`.

### Secrets

Secrets use **SOPS** with GPG. Nothing enabled is encrypted. Parts that bring encrypted secrets need the private key at `keys/flux-conductr-priv.asc` (`make gen-keys`, or `make import-keys`; a new key needs its fingerprint in [`.sops.yaml`](./.sops.yaml) and the secrets re-encrypted). OpenTofu puts it into the `sops-gpg` Secret, which is empty without it. Secrets the cluster needs at bootstrap (the Receiver token, Gitea's write access for image automation, Flux's commit-status token) are created by OpenTofu, not committed.

### Local Endpoints

The UIs are behind the cluster's one Gateway (Envoy Gateway), one listener each:

| UI        | Listener port |
|-----------|---------------|
| Grafana   | 3000          |
| Hubble UI | 8080          |
| Gitea     | 3030          |
| Flux      | 9080          |
| podinfo   | 9898          |

The Gateway's address is a LoadBalancer IP on the `kind` Docker network, given by cloud-provider-kind on the host (`make cloud-provider-kind`; one instance serves every kind cluster on the machine, and `cluster-up` starts it). `make cluster-urls` prints the URLs with each UI's login, read from the cluster, e.g. `grafana: http://172.18.0.12:3000  (login: admin / …)`. Grafana's password is generated per cluster; Gitea's is the chart's public default, a local throwaway. In Gitea, Flux's commit statuses show on each commit of `main`. The Flux UI is the Flux Operator's [web UI](https://fluxoperator.dev/web-ui/): no login, read-only (no Secrets, no actions), reachable by anyone on this host.

Loki, which is off, still publishes a NodePort when turned back on. Other copies of this repo may share the machine, so no host port is fixed: each one is picked once per checkout and kept in the gitignored `tf/.port-<workspace>-<service>` (`tools/kind-ports`). If something else holds a kept port, `make cluster-up` refuses; `make -C tf repick-ports` picks new ones, and the next apply recreates the cluster on them.

### Validation / CI

```shell
make test       # the Baseline check against kind-flux-conductr, whatever the current context (BASELINE_SETTLE_TIMEOUT, default 20m)
make test-unit  # its unit tests only
make validate   # tools/validate.sh: yq + kustomize build for all manifests, the Kyverno Deny policies
make rehearsal  # the Sync Rehearsal: what Flux would deploy, against a throwaway API server
make fmt        # tofu fmt --check --recursive
make lint       # go vet + tflint --recursive
```

GitHub workflows (tools provisioned with `jdx/mise-action`):
- **Pull Request** (`pr.yml`): runs `make fmt`, `make lint` and `make test-unit`
- **test** (`test.yaml`): runs `tools/validate.sh` and `make rehearsal`

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Plans

Tracked work items live in [`docs/plans/`](./docs/plans/), one folder per area.
Loose ends that are not Tickets yet, and the Tickets waiting on a human, are
in the Backlog, [`docs/TODO.md`](./docs/TODO.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Known Issues

- `make test` fails while the host disk is nearly full: the kind node sees the host's filesystem, and kube-prometheus-stack's `NodeFilesystemSpaceFillingUp` fires below about 15% free when the disk is filling. Free space, and it resolves.
- With `GIT_SERVER=github` (or another repo URL) there is no image automation: new podinfo tags are not committed. Only a human moves the branch a cluster reads there.
- Cilium and Tetragon need a Linux kernel with BTF. Checked on one Linux host (Arch, kernel 7.3) only; Docker Desktop on macOS is untested. A Trial that does not come up keeps `make test` from passing, like any other component.
- knative challenging (Some bits need `kustomize.toolkit.fluxcd.io/substitute: disabled` in our context, other things need tweaks to upstream yaml to play with GitOps "... configured")

## References

- [Flux Operator](https://fluxcd.control-plane.io/operator/)
- [Flux monitoring guide](https://fluxcd.io/flux/guides/monitoring/) and [flux2-monitoring-example](https://github.com/fluxcd/flux2-monitoring-example)
- [Flagger with the Gateway API](https://docs.flagger.app/tutorials/gatewayapi-progressive-delivery)
- [Cilium Grafana Observability Demo](https://github.com/isovalent/cilium-grafana-observability-demo)
- [Kind cluster with Cilium and no kube-proxy](https://medium.com/@charled.breteche/kind-cluster-with-cilium-and-no-kube-proxy-c6f4d84b5a9d)

## Contributing

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the Apache License 2.0. See [`LICENSE`](./LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
