# 06 — `update-flux` should work on `wip`

Status: wontfix — the workflow goes (ADR 0002)
Blocked by: none

The nightly `update-flux` workflow opens its PR against the default branch (`main`), while flux syncs `wip`. Make it target `wip`.

## Comments

2026-12-21 — Obsolete: the Flux Operator's FluxInstance replaces gotk-components.yaml and the update-flux workflow (baseline 01, 07).
