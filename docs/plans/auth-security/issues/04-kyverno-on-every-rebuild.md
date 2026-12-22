# 04 — Kyverno: on with every rebuild, or an off part

Status: needs-triage
Blocked by: none

The Kyverno spike ([03](./03-kyverno.md)) was proven and then turned off on a
fresh clone, as a Trial was defined then. On 2026-12-22 the Trial definition
changed across the siblings
(argocd-conductr [`9651e4f`](https://github.com/deas/argocd-conductr/commit/9651e4f)):
a Trial comes up with every cold rebuild, and the cluster is healthy without
it. Kyverno, off and with its Ticket done, is no Trial now but an off part,
like Knative. Pick one:

- **On, as a Trial:** uncomment `infra-kyverno`, `infra-kyverno-policies`,
  `apps-tenant-demo` and the source; every rebuild then runs the policies
  (Deny on unpinned or unlisted images and unsigned podinfo in `acme`).
  `make test` passed with it on (03's evidence); a cold rebuild takes about
  a minute longer.
- **Off part:** keep it as it is; drop "Trial" from its comments and the
  README, and it comes back only with a new claimed Ticket.

## Acceptance

- [ ] On: a cold rebuild brings it up and `make test` passes; with its
      Kustomizations removed the cluster still reaches the Baseline.
- [ ] Or off part: no file calls it a Trial.

## Comments

2026-12-22 — Filed because the Trial definition changed (argocd-conductr
`9651e4f`); until decided, the comments call it off, not a Trial.
