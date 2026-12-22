# 03 — `tools/validate.sh` fails on SOPS-encrypted Secrets

Status: done
Blocked by: none

`kubeconform -strict` rejects the top-level `sops:` block of every encrypted
Secret (`apps-automation`, `awssm`, `github`, `slack-ops-test`), so
`tools/validate.sh` and the **test** workflow fail at the first overlay that
contains one. All other manifests validate. Options: strip `.sops` with `yq`
before `kubeconform`, or skip `Secret` in strict mode. `argocd-conductr`
carries the same script, so fix both together.

## Comments

2026-12-21 — Fixed by baseline 03: `tools/validate.sh` skips Secrets in kubeconform. Close it?
2026-12-21 — Triage: done — fixed by baseline 03 (`tools/validate.sh` skips Secrets in kubeconform).
