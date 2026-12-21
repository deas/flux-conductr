# 02 — Host access: secrets and auth

Status: done
Blocked by: none

`make cluster-urls` shows the host URLs of the published services. Still open: easy access to their secrets and auth (e.g. the Grafana admin password).

## Acceptance

- [x] `make cluster-urls` prints each UI's login beside its URL: Grafana's
      admin user and password (from its Secret), Gitea's (`tools/gitea
      login`); none for Hubble UI and podinfo.
- [x] Read from the cluster at run time, nothing new committed.

## Comments

2026-12-21 — Triage: ready-for-agent — print the logins with the URLs.
2026-12-21 — Done (`f0fca1a`): `tools/gateway-urls` adds "(login: user /
password)" for Grafana (its Secret) and Gitea (`tools/gitea login`). Gitea's
UI had no URL, so it got a Gateway listener (`gitea`, :3030) and an
`HTTPRoute`: Flux's commit statuses (observability 07) are visible there.
Checked: Flux applied it, `make cluster-urls` lists four UIs with two
logins, Gitea answers 200 through the Gateway, the API accepts the printed
login, and a web login posts and redirects back to the Gateway address
(Gitea's `ROOT_URL` stays the in-cluster one; clone URLs shown in the UI are
in-cluster). Also fixed: the README called Grafana's login the chart default
`prom-operator`; it is generated per cluster.
