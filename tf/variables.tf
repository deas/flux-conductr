variable "kind_cluster_name" {
  type        = string
  description = "Cluster name"
  default     = "flux-conductr"
}

variable "kind_cluster_image" {
  type        = string
  description = "The kind node image, a Shared Component: keep it at argocd-conductr's"
  default     = "kindest/node:v1.36.4"
}

variable "git_server" {
  type        = string
  description = "Where Flux syncs from: gitea (the in-cluster Git Server, pushed the current branch), github, or a repo URL"
  default     = "gitea"
}

variable "sops_gpg_key_path" {
  type        = string
  description = "The SOPS GPG private key (an Out-of-git Input). Its sops-gpg Secret is created only when the file exists."
  default     = "../keys/flux-conductr-priv.asc"
}

variable "registry_mirrors" {
  type        = map(string)
  description = "Pull-through caches for the kind node, registry host => mirror URL, e.g. { \"docker.io\" = \"http://docker-proxy:5000\" }. Per machine: set them in the gitignored terraform.tfvars."
  default     = {}
}

variable "containerd_config_patches" {
  type        = list(string)
  description = "Extra containerd config patches for the kind node"
  default     = []
}

variable "dns_hosts" {
  type        = map(string)
  description = "Extra CoreDNS host entries, IP => name"
  default     = null
}

variable "extra_mounts" {
  type        = list(map(string))
  description = "Extra mounts for the kind node"
  default     = []
}

variable "extra_port_mappings" {
  type        = list(map(string))
  description = "NodePorts published on the host; `make apply` passes the ports kept for this checkout (../tools/kind-ports)"
  default     = []
}
