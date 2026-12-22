# 03 — Prune to Core Components

Status: done
Blocked by: none

Turn off what is not Core (Istio, Kiali, istio-ingress, Knative, external-secrets
and the AWS store, Loki, promtail, event-exporter, Slack provider and alerts,
`Terraform` CRs). Delete `clusters/production`, `apps/production`, the root
copies of the public keys, the placeholder sources (`acme-oci`,
`your-org`), the `e2e` workflow, the `google-secrets` block, `lib/ww-gitops`
and `lib/tf-controller` with their `Terraform` kind patches. Take sources of
off parts out of the default `sources` kustomization.

Done when: `make validate` passes and nothing enabled needs a cloud account.

## Comments

2026-12-21 — Done. Off: Istio, istio-ingress, Kiali, Knative, external-secrets,
Loki, promtail, Slack (secret, provider, alerts, AlertmanagerConfig), the
`Terraform` CRs, and for now Flagger (needs Istio; back in 06) and the image
automation objects (back in 06). Deleted as listed; `secret-github` too (only
the placeholder `acme-github` source used it). `make validate` passes; it now
skips Secrets in kubeconform, since SOPS-encrypted ones carry a `sops` field
(it failed on them before this Ticket). The enabled paths build no encrypted
Secret, so the Baseline needs no SOPS key at all today.
