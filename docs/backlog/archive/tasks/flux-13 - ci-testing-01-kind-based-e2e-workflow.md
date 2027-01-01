---
id: FLUX-13
title: 'ci-testing 01: kind-based e2e workflow'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.807Z'
labels: []
milestone: m-2
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 13000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The `e2e` workflow points at `clusters/staging`, which does not exist, and waits for nginx/redis/podinfo releases this repo does not deploy that way. Its steps are commented out. Bring back a kind-based e2e run against a cluster path that exists, with secrets that work in CI (sops key, Slack).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — baseline 03 deletes the e2e workflow; a kind run in CI would run make test (baseline 02).
2026-12-21 — Triage: wontfix — its workflow is deleted (baseline 03); a kind cluster in CI is ci-testing 02 now.

---
<!-- COMMENTS:END -->
