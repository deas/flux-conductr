# opentofu infra for flux conductr

Creates a `kind` cluster (Cilium as CNI with kube-proxy disabled, kubeadm
patches so kube-prometheus can scrape control plane metrics, optionally
pull-through registry caches and a CoreDNS hosts patch), then installs what
Flux takes over afterwards, each read from the file Flux manages it from:
Cilium (`../infrastructure/lib/config/cilium/release-cilium.yaml`), the Flux
Operator (`../clusters/local/flux-system/flux-operator.yaml`), Gitea
(`../infrastructure/lib/gitea/release-gitea.yaml`, with `git_server = "gitea"`)
and, after pushing the current branch to Gitea (`../tools/gitea push`) and
giving Flux a token to post commit statuses (`../tools/gitea status-token`), the
`FluxInstance` (`../clusters/local/flux-system/flux-instance.yaml`, its sync
URL set to the chosen Git Server). See ADR 0002.

## Usage

The root `Makefile` is the front door (`make cluster-up`, `make cluster-down`,
`make cluster-urls`); it selects the workspace and runs this directory's
`make apply` / `make quick-destroy`. Run those directly only for the cases it
does not cover:

```shell
make apply                        # TFVARS defaults to sample.tfvars; runs tofu init first if needed
make apply TFVARS=other.tfvars
make quick-destroy
```

Prefer `make apply` over a plain `tofu apply`: it creates `kind_cluster.default`
first, then reconciles the rest, and it passes the host ports.

`sample.tfvars` works as is: no keys are needed. The SOPS key
(`sops_gpg_key_path`) goes into the `sops-gpg` Secret when the file exists;
the Secret is empty otherwise. `terraform.tfvars` is optional and gitignored;
tofu auto-loads it before the var-file, so put local settings there
(`registry_mirrors`, mounts, `dns_hosts`, see the comments in
`sample.tfvars`). The var-file wins where both set a value. Changing
`registry_mirrors` recreates the cluster on its next apply.

The UIs are behind the cluster's Gateway, not NodePorts. `make apply` only
publishes the NodePorts of off parts (Loki) on host
ports picked once per checkout and workspace (kept in
`.port-<workspace>-<service>`, see `../tools/kind-ports`); `make urls` prints
them. If something else holds a kept port the apply refuses; `make
repick-ports` picks new ones, and the next apply recreates the cluster on
them.

Other targets (`make help`): `generate-docs`, `docker-update-restart`, `run-registry-proxy`,
`run-registry` (host port kept in `.registry-port`).

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| containerd\_config\_patches | Extra containerd config patches for the kind node | `list(string)` | `[]` | no |
| dns\_hosts | Extra CoreDNS host entries, IP => name | `map(string)` | `null` | no |
| extra\_mounts | Extra mounts for the kind node | `list(map(string))` | `[]` | no |
| extra\_port\_mappings | NodePorts published on the host; `make apply` passes the ports kept for this checkout (../tools/kind-ports) | `list(map(string))` | `[]` | no |
| git\_server | Where Flux syncs from: gitea (the in-cluster Git Server, pushed the current branch), github, or a repo URL | `string` | `"gitea"` | no |
| kind\_cluster\_image | The kind node image, a Shared Component: keep it at argocd-conductr's | `string` | `"kindest/node:v1.36.4"` | no |
| kind\_cluster\_name | Cluster name | `string` | `"flux-conductr"` | no |
| registry\_mirrors | Pull-through caches for the kind node, registry host => mirror URL, e.g. { "docker.io" = "http://docker-proxy:5000" }. Per machine: set them in the gitignored terraform.tfvars. | `map(string)` | `{}` | no |
| sops\_gpg\_key\_path | The SOPS GPG private key (an Out-of-git Input). Without the file the sops-gpg Secret is empty. | `string` | `"../keys/flux-conductr-priv.asc"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| cluster | The kind cluster (a list, as tools read it) |
| gitops\_repo\_url | The URL Flux syncs from |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
