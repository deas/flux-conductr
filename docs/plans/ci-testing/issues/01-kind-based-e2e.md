# 01 — kind-based e2e workflow

Status: wontfix
Blocked by: none

The `e2e` workflow points at `clusters/staging`, which does not exist, and waits for nginx/redis/podinfo releases this repo does not deploy that way. Its steps are commented out. Bring back a kind-based e2e run against a cluster path that exists, with secrets that work in CI (sops key, Slack).

## Comments

2026-12-21 — baseline 03 deletes the e2e workflow; a kind run in CI would run make test (baseline 02).
2026-12-21 — Triage: wontfix — its workflow is deleted (baseline 03); a kind cluster in CI is ci-testing 02 now.
