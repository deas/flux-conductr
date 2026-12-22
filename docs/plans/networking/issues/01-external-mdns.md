# 01 — External (M)DNS

Status: wontfix
Blocked by: none

External (M)DNS. Manifests exist in `apps/infra/external-mdns` but are not enabled.

## Comments
2026-12-21 — Triage: ready-for-human — are names like `grafana.local` for the Gateway worth a Trial?
2026-12-22 — Decision: wontfix. The Gateway IP from cloud-provider-kind is on a Docker bridge, where multicast DNS is fragile, and `make cluster-urls` prints the URLs. The manifests in `apps/infra/external-mdns` are deleted.
