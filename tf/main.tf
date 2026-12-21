# Bootstrap: the kind cluster, then cilium (no CNI without it), the Flux
# Operator, the Git Server and a FluxInstance (ADR 0002). Each is read from the
# file Flux manages it from afterwards, so tofu and Flux install the same.
locals {
  repo_root = abspath("${path.module}/..")

  cilium_release = yamldecode(file("${local.repo_root}/infrastructure/lib/config/cilium/release-cilium.yaml")).spec
  cilium_repo    = yamldecode(file("${local.repo_root}/infrastructure/lib/sources/cilium.yaml")).spec.url
  cilium_values = [
    yamlencode(local.cilium_release.values),
    # No ServiceMonitor CRDs and no monitoring namespace yet at bootstrap
    yamlencode({
      hubble = {
        metrics = {
          dashboards     = { enabled = false }
          serviceMonitor = { enabled = false }
        }
        relay = { prometheus = { serviceMonitor = { enabled = false } } }
      }
    })
  ]

  flux_operator_docs = [for d in split("\n---\n", file("${local.repo_root}/clusters/local/flux-system/flux-operator.yaml")) : yamldecode(d)]
  flux_operator_url  = one([for d in local.flux_operator_docs : d.spec.url if d.kind == "OCIRepository"])
  flux_operator_tag  = one([for d in local.flux_operator_docs : d.spec.ref.tag if d.kind == "OCIRepository"])

  flux_instance = yamldecode(file("${local.repo_root}/clusters/local/flux-system/flux-instance.yaml"))

  gitea_release = yamldecode(file("${local.repo_root}/infrastructure/lib/gitea/release-gitea.yaml")).spec
  gitea_repo    = yamldecode(file("${local.repo_root}/infrastructure/lib/sources/gitea.yaml")).spec.url
  gitea_enabled = var.git_server == "gitea"

  gitops_repo_url = (
    local.gitea_enabled ? "http://gitea-http.gitea.svc.cluster.local:3000/gitea_admin/flux-conductr.git" :
    var.git_server == "github" ? local.flux_instance.spec.sync.url :
    var.git_server
  )
}

# kubeadm binds control-plane metrics to 127.0.0.1; Prometheus needs them on
# the node IP or its TargetDown alerts fire forever (kubeadm v1beta3 maps).
locals {
  control_plane_metrics_patches = [
    <<-EOF
    kind: ClusterConfiguration
    controllerManager:
      extraArgs:
        bind-address: "0.0.0.0"
    scheduler:
      extraArgs:
        bind-address: "0.0.0.0"
    etcd:
      local:
        extraArgs:
          listen-metrics-urls: "http://0.0.0.0:2381"
    EOF
  ]
}

# Pull-through caches: containerd reads one hosts.toml per registry from
# certs.d, which the node mounts from tf/.registry-mirrors (gitignored).
locals {
  registry_mirrors_dir = abspath("${path.module}/.registry-mirrors")
  registry_upstreams   = { "docker.io" = "https://registry-1.docker.io" }
  registry_mirror_patches = length(var.registry_mirrors) == 0 ? [] : [
    <<-EOF
    [plugins."io.containerd.grpc.v1.cri".registry]
      config_path = "/etc/containerd/certs.d"
    EOF
  ]
  registry_mirror_mounts = length(var.registry_mirrors) == 0 ? [] : [{
    container_path = "/etc/containerd/certs.d"
    host_path      = local.registry_mirrors_dir
  }]
}

resource "local_file" "registry_mirror" {
  for_each        = var.registry_mirrors
  filename        = "${local.registry_mirrors_dir}/${each.key}/hosts.toml"
  file_permission = "0644"
  content         = <<-EOF
    server = "${lookup(local.registry_upstreams, each.key, "https://${each.key}")}"

    [host."${each.value}"]
      capabilities = ["pull", "resolve"]
    EOF
}

resource "kind_cluster" "default" {
  name           = var.kind_cluster_name
  wait_for_ready = false # no CNI until cilium
  depends_on     = [local_file.registry_mirror]
  kind_config {
    kind                      = "Cluster"
    api_version               = "kind.x-k8s.io/v1alpha4"
    containerd_config_patches = concat(local.registry_mirror_patches, var.containerd_config_patches)
    node {
      role                   = "control-plane"
      image                  = var.kind_cluster_image
      kubeadm_config_patches = local.control_plane_metrics_patches
      dynamic "extra_mounts" {
        for_each = concat(local.registry_mirror_mounts, var.extra_mounts)
        content {
          container_path = extra_mounts.value["container_path"]
          host_path      = extra_mounts.value["host_path"]
        }
      }
      dynamic "extra_port_mappings" {
        for_each = var.extra_port_mappings
        content {
          container_port = extra_port_mappings.value["container_port"]
          host_port      = extra_port_mappings.value["host_port"]
        }
      }
    }
    networking {
      disable_default_cni = true   # cilium instead of kindnet
      kube_proxy_mode     = "none" # cilium replaces it
    }
  }
}

# Be careful with this module. It will patch coredns configmap ;)
module "coredns" {
  source = "github.com/deas/terraform-modules//coredns?ref=381857f23ebe471ae34c158ef31382ff58fd1d40"
  hosts  = var.dns_hosts
  count  = var.dns_hosts != null ? 1 : 0
}

# Without kube-proxy, cilium reaches the API server at the control-plane node,
# whose name is per cluster; the cilium values point at this ConfigMap.
resource "kubernetes_config_map_v1" "cilium_k8s_service" {
  metadata {
    name      = "cilium-k8s-service"
    namespace = "kube-system"
  }
  data = {
    host = "${var.kind_cluster_name}-control-plane"
  }
}

resource "helm_release" "cilium" {
  name       = local.cilium_release.releaseName
  repository = local.cilium_repo
  chart      = "cilium"
  version    = local.cilium_release.chart.spec.version
  namespace  = "kube-system"
  values     = local.cilium_values
  depends_on = [kubernetes_config_map_v1.cilium_k8s_service]
}

resource "helm_release" "flux_operator" {
  name             = "flux-operator"
  repository       = trimsuffix(local.flux_operator_url, "/flux-operator")
  chart            = "flux-operator"
  version          = local.flux_operator_tag
  namespace        = "flux-system"
  create_namespace = true
  depends_on       = [helm_release.cilium]
  # Flux upgrades it from clusters/local/flux-system/flux-operator.yaml and
  # records the chart's OCI digest in the version (0.65.0+<digest>).
  lifecycle {
    ignore_changes = [version]
  }
}

# Always there, so the Kustomizations' decryption works without the key as
# long as nothing they apply is encrypted; with the key file, it holds it.
resource "kubernetes_secret_v1" "sops_gpg" {
  metadata {
    name      = "sops-gpg"
    namespace = "flux-system"
  }
  data       = fileexists(var.sops_gpg_key_path) ? { "sops.asc" = file(var.sops_gpg_key_path) } : {}
  depends_on = [helm_release.flux_operator]
}

resource "random_password" "gitea_receiver_token" {
  length  = 32
  special = false
}

resource "kubernetes_secret_v1" "gitea_receiver_token" {
  metadata {
    name      = "gitea-receiver-token"
    namespace = "flux-system"
  }
  data = {
    token = random_password.gitea_receiver_token.result
  }
  depends_on = [helm_release.flux_operator]
}

# Image automation pushes to the Git Server with this (the chart's default
# admin, a local throwaway; tools/gitea uses the same).
resource "kubernetes_secret_v1" "gitea_auth" {
  count = local.gitea_enabled ? 1 : 0
  metadata {
    name      = "gitea-auth"
    namespace = "flux-system"
  }
  data = {
    username = "gitea_admin"
    password = "r8sA8CPHD9!bt6d"
  }
  depends_on = [helm_release.flux_operator]
}

resource "helm_release" "gitea" {
  count            = local.gitea_enabled ? 1 : 0
  name             = local.gitea_release.releaseName
  repository       = local.gitea_repo
  chart            = "gitea"
  version          = local.gitea_release.chart.spec.version
  namespace        = "gitea"
  create_namespace = true
  values           = [yamlencode(local.gitea_release.values)]
  depends_on       = [helm_release.cilium]
}

# Flux's first sync reads the Git Server, so the current branch goes there
# first; every apply pushes it again.
resource "terraform_data" "gitea_push" {
  count            = local.gitea_enabled ? 1 : 0
  triggers_replace = [timestamp()]
  provisioner "local-exec" {
    command = "${local.repo_root}/tools/gitea push"
    environment = {
      KIND_CLUSTER = var.kind_cluster_name
    }
  }
  depends_on = [helm_release.gitea]
}

# Flux posts each sync result to Gitea as a commit status with this token.
resource "terraform_data" "gitea_status_token" {
  count            = local.gitea_enabled ? 1 : 0
  triggers_replace = [timestamp()]
  provisioner "local-exec" {
    command = "${local.repo_root}/tools/gitea status-token"
    environment = {
      KIND_CLUSTER = var.kind_cluster_name
    }
  }
  depends_on = [terraform_data.gitea_push]
}

resource "kubectl_manifest" "flux_instance" {
  yaml_body = yamlencode(merge(local.flux_instance, {
    spec = merge(local.flux_instance.spec, {
      sync = merge(local.flux_instance.spec.sync, { url = local.gitops_repo_url })
    })
  }))
  depends_on = [
    helm_release.flux_operator,
    kubernetes_secret_v1.sops_gpg,
    terraform_data.gitea_push,
    terraform_data.gitea_status_token,
  ]
}
