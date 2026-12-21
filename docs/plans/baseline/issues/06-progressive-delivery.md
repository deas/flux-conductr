# 06 — Flagger canary and image automation on wip

Status: ready-for-agent
Blocked by: 05

Flagger with its Gateway API provider on the Envoy Gateway; podinfo (`acme`)
runs as a canary. Image automation on the current `image.toolkit.fluxcd.io`
API checks out and pushes the Tracked Branch `wip` on the Git Server;
`gitops_branch` goes everywhere. Covers promotion-gitops 01 (canary part).

Done when: a new podinfo tag reaches the cluster through a canary without a
human merge, and `make test` stays green.
