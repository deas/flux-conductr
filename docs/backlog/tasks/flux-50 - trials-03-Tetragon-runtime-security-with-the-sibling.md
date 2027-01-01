---
id: FLUX-50
title: 'trials 03: Tetragon runtime security (with the sibling)'
status: needs-human
assignee: []
created_date: '2027-01-01T12:30:53Z'
updated_date: '2027-01-01T12:30:57Z'
field_updated_at:
  content: '2027-01-01T12:30:57.610Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 50000
workflow_history:
  - at: '2027-01-01T12:30:53Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Type: Trial

argocd-conductr filed
trials 07 "Tetragon runtime security on the Hub" (ARGO-99 in argocd-conductr):
Tetragon, from the Cilium project both repos run, detects shells, writes to
sensitive files and privilege gain, alerts through Prometheus, and kills
shells in one namespace. Kyverno (auth-security 03) checks what may start;
nothing here watches what a process does once its pod runs.

The same here, at the sibling's chart and values (its `main` `0dbf8ea`):

Status before the conversion: in progress — proven, cold rebuild included; one quiet hour and the finding remain
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Tetragon chart **1.8.0** (`https://helm.cilium.io`, a `HelmRepository` in `apps/infra/sources`) in `kube-system`, in `apps/infra/tetragon`, with an `infra-tetragon` Kustomization in `envs/local/infrastructure.yaml` that comes up with every cold rebuild.
- [ ] #2 A separate `apps/infra/tetragon-policies` (`infra-tetragon-policies`, `dependsOn` `infra-tetragon`, which has `wait: true`) holds only `TracingPolicyNamespaced` resources, ported from the sibling's `apps/infra/tetragon-policies/base`: shell or package manager, sensitive file write, privilege gain.
- [ ] #3 They apply in `podinfo-test` and `podinfo-prod`; in `podinfo-test` only, a starting shell is killed (`Sigkill`).
- [ ] #4 Prometheus scrapes Tetragon (`ServiceMonitor`); a `PrometheusRule` alerts when a policy matches, and the alert reaches the alert sink (observability 07); a Grafana dashboard shows events by policy and namespace.
- [ ] #5 `make validate` and `make test-unit` pass; after a cold rebuild every Kustomization is Ready and `make test` passes.
- [ ] #6 `kubectl exec ... -- sh` in `podinfo-prod` shows an event and an alert; in `podinfo-test` the shell is killed (exit 137) and alerts too.
- [ ] #7 One hour of normal running raises none of these alerts; Tetragon's CPU and memory use is recorded.
- [ ] #8 A finding (in this Ticket's comments) says whether it graduates. If both repos keep it, it joins argocd-conductr's `test/shared-components.yaml` (a Ticket there).
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:30:57Z

---

2026-12-22 — Decision: file it here, build it after the sibling.
2026-12-22 — The Trial definition changed (argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f), the user's choice across the siblings): a Trial comes up with every cold rebuild, and the cluster is healthy without it. It comes up with every rebuild, not as a commented Kustomization.
2026-12-22 — The sibling picked chart 1.8.0 and its values (`main` `0dbf8ea`; its Ticket is still `ready-for-agent`, not yet proven on its cluster). Decision: ready-for-agent here, mirrored on podinfo's stages.
2026-12-22 — Built: `apps/infra/tetragon` (HelmRelease on the `cilium`
HelmRepository, the sibling's values; the `TetragonPolicyMatched` rule and the
dashboard in `monitoring`) and `apps/apps/podinfo/tetragon` (the sibling's
three policies; `test` adds Sigkill). Prod's namespace exists only after the
first release, so its policies are a third resource of the `podinfo-prod`
ResourceSet (`podinfo-prod-tetragon`, from the Tracked Branch, not the tag).
`make validate` and `make test-unit` pass. Open: the checks on the cluster.
2026-12-22 — On the running cluster (no cold rebuild yet):
- After `make gitea-push`, all 22 Kustomizations Ready: `infra-tetragon`,
  `apps-podinfo-tetragon-test` and `podinfo-prod-tetragon`; six
  `TracingPolicyNamespaced`.
- `kubectl exec ... -- sh` in `podinfo-test`: exit 137 (Sigkill); in
  `podinfo-prod`: runs, one event. Both seen as `runc`, as the sibling found.
- A write to `/etc/passwd` from podinfo fails on file permissions (podinfo
  is not root) before the policy sees it; from a root debug container
  (`busybox:1.37`) in a prod pod, the write and `su root` matched
  `sensitive-file-write` and `privilege-gain`. The pod was deleted after.
- `TetragonPolicyMatched` fired for all four policies that matched, reached
  the alert sink, and resolved about 10 minutes later.
- `make test` passed with all of it on.
- Overhead: agent 9m CPU, 296 MiB; export-stdout 1m, ~0 MiB; operator 1m,
  16 MiB.
- No match between 21:40 and 22:17. Open: the full quiet hour, then the
  finding (to the sibling too: its trials 07 has not run there yet).
2026-12-22 — Cold rebuild from `df97589`: `make cluster-down`, `make
cluster-up` (22:28–22:29), `make test` passed (226 s), 20 Kustomizations
Ready with `infra-tetragon` and `apps-podinfo-tetragon-test`; prod empty (no
tags). `tools/promote podinfo 1.0.0` then brought `podinfo-prod` and
`podinfo-prod-tetragon` with prod's three policies (22 Ready). The old
cluster saw no match from 21:40 until its teardown at 22:28.

---

author: @claude
created: 2027-01-01T12:30:57Z

---

Converted on 2027-01-01. No criterion was ticked in the old file, although the comments of 2026-12-22 record evidence for most of them. They are left as they were: whoever finishes this ticks them against that evidence. The policies are in `apps/apps/podinfo/tetragon`, not in `apps/infra/tetragon-policies` as criterion 2 says.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:30:57Z by @claude

> Tetragon is built and proven, cold rebuild included. Open are one quiet hour on the running cluster and the finding. May an agent do both from the Main checkout?
<!-- SECTION:QUESTIONS:END -->
