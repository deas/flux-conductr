# 03 — Tetragon runtime security (with the sibling)

Status: needs-triage — after argocd-conductr's trials 07
Blocked by: argocd-conductr trials 07
Type: Trial

argocd-conductr filed
[trials 07 "Tetragon runtime security on the Hub"](https://github.com/deas/argocd-conductr/blob/main/docs/plans/trials/issues/07-tetragon-runtime-security.md):
Tetragon, from the Cilium project both repos run, detects shells, writes to
sensitive files and privilege gain, alerts through Prometheus, and kills
shells in one namespace. Kyverno (auth-security 03) checks what may start;
nothing here watches what a process does once its pod runs.

The same here, once the sibling has picked the chart version and values:
Tetragon as a Trial (`apps/infra/tetragon`, an `infra-tetragon`
Kustomization that comes up with every cold rebuild), its `TracingPolicy`s on `acme`, a `ServiceMonitor` and an
alert, and a finding on whether it graduates. If both repos keep it, it is a
Shared Component at the same version.

## Comments

2026-12-22 — Decision: file it here, build it after the sibling.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. It comes up with every rebuild, not as a commented Kustomization.
