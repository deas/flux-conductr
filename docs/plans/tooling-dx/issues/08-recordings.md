# 08 — Recordings of the loops, like argocd-conductr's

Status: ready-for-human — the bring-up needs a cold rebuild
Blocked by: none

Scripted sessions (`assets/*.sh`) recorded with asciinema and rendered to the
README's GIFs, ported from argocd-conductr's tooling-dx 11 and 15 to 17.

- [x] The Change loop, a refused push, and a promotion with its rollback are
      recorded, and shown in the README with real time and speed.
- [x] The recordings hold no secret and no path of this machine; the cluster
      ends back on the checkout's HEAD.
- [ ] A cold bring-up is recorded (`make record-bring-up`) and shown in the
      README. It needs `make cluster-down` first.
