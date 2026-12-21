# 03 — Prune to Core Components

Status: ready-for-agent
Blocked by: none

Turn off what is not Core (Istio, Kiali, istio-ingress, Knative, external-secrets
and the AWS store, Loki, promtail, event-exporter, Slack provider and alerts,
`Terraform` CRs). Delete `clusters/production`, `apps/production`, the root
copies of the public keys, the placeholder sources (`acme-oci`,
`your-org`), the `e2e` workflow, the `google-secrets` block, `lib/ww-gitops`
and `lib/tf-controller` with their `Terraform` kind patches. Take sources of
off parts out of the default `sources` kustomization.

Done when: `make validate` passes and nothing enabled needs a cloud account.
