# 08 — Recordings of the loops, like argocd-conductr's

Status: done
Blocked by: none

Scripted sessions (`assets/*.sh`) recorded with asciinema and rendered to the
README's GIFs, ported from argocd-conductr's tooling-dx 11 and 15 to 17.

- [x] The Change loop, a refused push, and a promotion with its rollback are
      recorded, and shown in the README with real time and speed.
- [x] The recordings hold no secret and no path of this machine; the cluster
      ends back on the checkout's HEAD.
- [x] A cold bring-up is recorded (`make record-bring-up`) and shown in the
      README: 32 of 32 Kustomizations and HelmReleases Ready after 5:33,
      `make test` passed at 5:49 (2026-12-29).
