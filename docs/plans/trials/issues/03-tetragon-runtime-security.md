# 03 — Tetragon runtime security (with the sibling)

Status: in progress — built and checked statically; the proofs on the cluster remain
Blocked by: none
Type: Trial

argocd-conductr filed
[trials 07 "Tetragon runtime security on the Hub"](https://github.com/deas/argocd-conductr/blob/main/docs/plans/trials/issues/07-tetragon-runtime-security.md):
Tetragon, from the Cilium project both repos run, detects shells, writes to
sensitive files and privilege gain, alerts through Prometheus, and kills
shells in one namespace. Kyverno (auth-security 03) checks what may start;
nothing here watches what a process does once its pod runs.

The same here, at the sibling's chart and values (its `main` `0dbf8ea`):

- [ ] Tetragon chart **1.8.0** (`https://helm.cilium.io`, a `HelmRepository`
      in `apps/infra/sources`) in `kube-system`, in `apps/infra/tetragon`,
      with an `infra-tetragon` Kustomization in `envs/local/infrastructure.yaml`
      that comes up with every cold rebuild.
- [ ] A separate `apps/infra/tetragon-policies` (`infra-tetragon-policies`,
      `dependsOn` `infra-tetragon`, which has `wait: true`) holds only
      `TracingPolicyNamespaced` resources, ported from the sibling's
      `apps/infra/tetragon-policies/base`: shell or package manager,
      sensitive file write, privilege gain.
- [ ] They apply in `podinfo-test` and `podinfo-prod`; in `podinfo-test`
      only, a starting shell is killed (`Sigkill`).
- [ ] Prometheus scrapes Tetragon (`ServiceMonitor`); a `PrometheusRule`
      alerts when a policy matches, and the alert reaches the alert sink
      (observability 07); a Grafana dashboard shows events by policy and
      namespace.
- [ ] `make validate` and `make test-unit` pass; after a cold rebuild every
      Kustomization is Ready and `make test` passes.
- [ ] `kubectl exec ... -- sh` in `podinfo-prod` shows an event and an
      alert; in `podinfo-test` the shell is killed (exit 137) and alerts too.
- [ ] One hour of normal running raises none of these alerts; Tetragon's
      CPU and memory use is recorded.
- [ ] A finding (in this Ticket's comments) says whether it graduates. If
      both repos keep it, it joins argocd-conductr's
      `test/shared-components.yaml` (a Ticket there).

## Comments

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
