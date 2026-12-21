# 02 — Host access: secrets and auth

Status: ready-for-agent
Blocked by: none

`make cluster-urls` shows the host URLs of the published services. Still open: easy access to their secrets and auth (e.g. the Grafana admin password).

## Acceptance

- [ ] `make cluster-urls` prints each UI's login beside its URL: Grafana's
      admin user and password (from its Secret), Gitea's (`tools/gitea
      login`); none for Hubble UI and podinfo.
- [ ] Read from the cluster at run time, nothing new committed.

## Comments

2026-12-21 — Triage: ready-for-agent — print the logins with the URLs.
