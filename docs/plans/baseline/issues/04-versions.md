# 04 — Versions: latest, exact pins, Shared at the sibling's

Status: ready-for-agent
Blocked by: 02, 03

Every enabled chart, `.tool-versions` and the kind node image on its latest
stable release with an exact pin; Shared Components (Cilium, kube-prometheus-stack,
metrics-server, kind node image) at `argocd-conductr`'s exact version.
Enable the Flux monitoring config (observability 02). Fix alerts that fire
permanently on kind (e.g. control-plane scraping), as the sibling did.

Done when: `make test` is green on a fresh cluster.
