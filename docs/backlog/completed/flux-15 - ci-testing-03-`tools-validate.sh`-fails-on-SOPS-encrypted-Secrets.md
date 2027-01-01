---
id: FLUX-15
title: 'ci-testing 03: `tools/validate.sh` fails on SOPS-encrypted Secrets'
status: done
assignee: []
created_date: '2027-01-01T12:30:51Z'
updated_date: '2027-01-01T12:30:54Z'
field_updated_at:
  content: '2027-01-01T12:30:54.901Z'
labels: []
milestone: m-2
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 15000
workflow_history:
  - at: '2027-01-01T12:30:51Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`kubeconform -strict` rejects the top-level `sops:` block of every encrypted
Secret (`apps-automation`, `awssm`, `github`, `slack-ops-test`), so
`tools/validate.sh` and the **test** workflow fail at the first overlay that
contains one. All other manifests validate. Options: strip `.sops` with `yq`
before `kubeconform`, or skip `Secret` in strict mode. `argocd-conductr`
carries the same script, so fix both together.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:54Z

---

2026-12-21 — Fixed by baseline 03: `tools/validate.sh` skips Secrets in kubeconform. Close it?
2026-12-21 — Triage: done — fixed by baseline 03 (`tools/validate.sh` skips Secrets in kubeconform).

---
<!-- COMMENTS:END -->
