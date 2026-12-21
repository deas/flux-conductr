output "cluster" {
  value       = [kind_cluster.default]
  description = "The kind cluster (a list, as tools read it)"
  sensitive   = true
}

output "gitops_repo_url" {
  value       = local.gitops_repo_url
  description = "The URL Flux syncs from"
}
