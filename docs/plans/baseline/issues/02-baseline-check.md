# 02 — Baseline check: make test

Status: ready-for-agent
Blocked by: 01

Port `argocd-conductr`'s `test/` Go suite: plain cluster state (Flux
`Kustomization`s, `HelmRelease`s and sources with their `Ready` condition,
firing alerts, stuck pods as evidence), a pure verdict with unit tests, and a
live gather that waits `BASELINE_SETTLE_TIMEOUT`. `make test` runs it; Go goes
into `.tool-versions`.

Done when: the verdict tests pass, and the live check is shown to fail on a
temporarily broken component and on a temporarily firing alert (both
reverted). It may fail on the real cluster until 04.
