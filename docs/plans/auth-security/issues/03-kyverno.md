# 03 — Kyverno spike: guardrails for the platform

Status: claimed @claude
Blocked by: none
Type: Trial (off on a fresh clone; kept for learning and experimentation)

Bring Kyverno back as a working Trial: policies that guard what this
platform actually runs, proven through Git the same way as the Baseline
tickets. Today only the `HelmRepository` source exists
(`apps/infra/sources/kyverno.yaml`, commented in its
`kustomization.yaml`).

## Steps

1. **Check first:** Kyverno chart 3.10.0 (Kyverno v1.20.0, latest stable on
   2026-12-21) beside Cilium on kind; whether podinfo images are signed with
   cosign (keyless, from its GitHub release workflow).
2. **Install:** `apps/infra/kyverno` (HelmRelease, exact pin), its
   source on, with its own Kustomization (`wait: true`) in
   `envs/local/infrastructure.yaml`; policies in `apps/infra/kyverno-policies`
   with a Kustomization that `dependsOn` it (they need the CRDs).
3. **Validate, Audit then Enforce:** pods in `acme` set resource requests and
   no `:latest` tag; images come from an allow-list. Violations show as
   `PolicyReport`s; Kyverno's metrics in Prometheus and one Grafana panel.
4. **Mutate:** default labels and resource requests where missing.
5. **Generate:** a namespace labelled as a tenant gets a default-deny
   `NetworkPolicy` and a `ResourceQuota`, kept in sync.
6. **Flux lock-down** (Flux's multi-tenancy pattern): sources only from the
   in-cluster Gitea; tenant `Kustomization`s run with their own service
   account.
7. **Optional:** `verifyImages` for podinfo, so image automation's bumps
   roll out only when signed (if step 1 finds signatures).
8. **Shift left:** the Kyverno CLI pinned in `.tool-versions`, and
   `make validate` runs the policies against the rendered manifests.

## Acceptance

- [ ] Turned on, `make test` passes (Audit-mode reports do not fire alerts).
- [ ] Through Git: a commit that breaks an Enforce policy is denied, the
      `Kustomization` fails and Gitea marks the commit red (observability
      07); its revert recovers both.
- [ ] A generated tenant namespace gets its NetworkPolicy and quota; deleting
      them brings them back.
- [ ] `make validate` reports the same violation before it reaches the
      cluster.
- [ ] Turned off again, a fresh clone still reaches the Baseline.

## Comments

2026-12-21 — Filed as "Introduce Kyverno" from the README's TODO.
2026-12-21 — Triage: kept for learning and experimentation (not deleted with
the never-worked leftovers); rescoped to this spike, `ready-for-agent`.
