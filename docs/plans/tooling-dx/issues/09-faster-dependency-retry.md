# 09 — Flux asks again for a dependency after 5 s, not 30

Status: ready-for-human — built; the proof on the cluster remains
Blocked by: none

kustomize-controller asks again for a dependency that is not Ready only every
30 s by default, so a pushed change waits once per level of `dependsOn`. In
ka0s, four levels deep, one took 108 s to arrive (its tooling-dx 14).

## Acceptance

- [x] The `FluxInstance` passes `--requeue-dependency=5s` to
      kustomize-controller, and to no other controller.
- [ ] Proven on the cluster: kustomize-controller runs with it, `make test` passes.
