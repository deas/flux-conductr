# 06 — Stage propagation with OCI artifacts (rendered Freight)

Status: ready-for-agent
Blocked by: none (05 done)
Type: Trial

The follow-up to 05, closest to the sibling's Rendered Configs: the test
overlay is `kustomize build`-rendered and pushed with `flux push artifact` to
an OCI registry (Gitea's built-in package registry, or `make -C tf
run-registry`). Promotion is `flux tag artifact …:<digest> --tag prod`; prod's
`OCIRepository` follows `prod`, or an `OCIArtifactTag`
`ResourceSetInputProvider` follows a semver range.

- Pros: hydrated, immutable output, diffable (`flux diff artifact`); git stays
  human-only.
- Cons: a registry to run, and a push step per change.

## Acceptance

- [ ] The 05 scenario with OCI artifacts in place of git tags, and a
      comparison with 05 (effort, clarity, what the diff shows) to decide
      which one stays.

## Comments

2026-12-21 — Filed with 05, open for a human to triage.
2026-12-22 — Decision: ready-for-agent once 05 is done; its comparison with 05 decides which approach stays.
