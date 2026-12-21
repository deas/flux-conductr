# opentofu infra for flux conductr

Creates a `kind` cluster (Cilium as CNI with kube-proxy disabled, kubeadm patches so kube-prometheus can scrape control plane metrics), optionally Metallb and a CoreDNS hosts patch, and installs flux syncing `../clusters/local/flux-system`. Cilium is installed via helm from the values in `../infrastructure/lib/config/cilium/release-cilium.yaml` so flux can take it over later.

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

`sample.tfvars` works as is once `../tools/gen-keys.sh` has created the keys:
`id_rsa_fluxbot_ro_path` and `id_rsa_fluxbot_ro_pub_path` default to `null` but
are effectively required, and the sops gpg private key is passed via
`additional_keys` (secret `sops-gpg`). `terraform.tfvars` is optional and
gitignored; tofu auto-loads it before the var-file, so put local settings there
(mirrors, mounts, `dns_hosts`, see the comments in `sample.tfvars`). The
var-file wins where both set a value.

`make apply` publishes the cluster's NodePort services (Grafana, Loki, Zipkin,
Istio ingress, Weave GitOps, Hubble UI) on host ports picked once per checkout
and workspace (kept in `.port-<workspace>-<service>`, see
`../tools/kind-ports`) and prints their URLs; `make urls` prints them again.
It always passes `extra_port_mappings`, so the fixed ports in its default
below are not used. If something else holds a kept port the apply refuses;
`make repick-ports` picks new ones, and the next apply recreates the cluster
on them.

Other targets (`make help`): `flux-destroy` (broken), `docker-update-restart`,
`run-registry-proxy`, `run-registry` (host port kept in `.registry-port`).

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| additional\_keys | n/a | `map(any)` | `{}` | no |
| cilium\_helmrelease\_path | n/a | `string` | `"../infrastructure/lib/config/cilium/release-cilium.yaml"` | no |
| containerd\_config\_patches | n/a | `list(string)` | `[]` | no |
| dns\_hosts | n/a | `map(string)` | `null` | no |
| extra\_mounts | n/a | `list(map(string))` | `[]` | no |
| extra\_port\_mappings | n/a | `list(map(string))` | <pre>[<br>  {<br>    "container_port": 30080,<br>    "host_port": 3000<br>  },<br>  {<br>    "container_port": 30180,<br>    "host_port": 3100<br>  },<br>  {<br>    "container_port": 30280,<br>    "host_port": 9411<br>  },<br>  {<br>    "container_port": 30380,<br>    "host_port": 10080<br>  },<br>  {<br>    "container_port": 30480,<br>    "host_port": 10180<br>  },<br>  {<br>    "container_port": 30580,<br>    "host_port": 10280<br>  }<br>]</pre> | no |
| flux\_kustomization\_path | n/a | `string` | `"../clusters/local/flux-system"` | no |
| id\_rsa\_fluxbot\_ro\_path | n/a | `string` | `null` | no |
| id\_rsa\_fluxbot\_ro\_pub\_path | n/a | `string` | `null` | no |
| kind\_cluster\_image | n/a | `string` | `"kindest/node:v1.27.3"` | no |
| kind\_cluster\_name | Cluster name | `string` | `"flux-conductr"` | no |
| metallb | n/a | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster | Object describing the whole created project |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->