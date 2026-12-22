# Works as is: no keys needed. Per-machine settings go into the gitignored
# terraform.tfvars, which is loaded first.
#
# kind_cluster_image = "kindest/node:v1.36.4"
# git_server         = "gitea" # or github, or a repo URL; `make cluster-up` passes GIT_SERVER
# sops_gpg_key_path  = "../keys/flux-conductr-priv.asc"
# dns_hosts          = { "192.168.1.121" = "proxy.local" }
#
# Pull-through caches on the kind Docker network (`make -C tf run-registry-proxy`
# starts one registry:2 per upstream):
# registry_mirrors = {
#   "docker.io"       = "http://docker-proxy:5000"
#   "quay.io"         = "http://quay-proxy:5000"
#   "registry.k8s.io" = "http://k8s-proxy:5000"
#   "ghcr.io"         = "http://ghcr-proxy:5000"
# }
#
# The host ports are never fixed: `make apply` passes extra_port_mappings with
# the ports kept for this checkout (../tools/kind-ports).
