# 09 — Flux asks again for a dependency after 5 s, not 30

Status: done
Blocked by: none

kustomize-controller asks again for a dependency that is not Ready only every
30 s by default, so a pushed change waits once per level of `dependsOn`. In
ka0s, four levels deep, one took 108 s to arrive (its tooling-dx 14).

## Acceptance

- [x] The `FluxInstance` passes `--requeue-dependency=5s` to
      kustomize-controller, and to no other controller.
- [x] Proven on the cluster: kustomize-controller runs with it, `make test` passes.

## Comments

2026-12-29 — Measured with `make gitea-push`, from the pushed commit to the
last Kustomization in `flux-system` Ready on it (four levels of `dependsOn`
deep), one push each on a warm cluster with no other kind cluster running:
21 s instead of 124. Each level took about 5 s instead of 30. The pushes
changed no component's manifests, so this is the waiting alone.
`make test` passed with the flag on.
