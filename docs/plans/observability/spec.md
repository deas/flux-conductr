# Observability

No Backlog item yet. This Plan collects the open ideas for one area, as Tickets
a human has not triaged. They came from the "TODO" section of `README.md`.
Its Tickets are in `docs/backlog/`, under the milestone `observability`, and this spec
adds nothing beyond them.

05 (HTTP metrics from the Gateway's Envoy) and 06 (tracing, shared with `argocd-conductr`'s
observability 04) replace what Kiali and Zipkin gave before Istio was deleted.
07 (notifications) and 08 (logs, with events) fill the gaps found in the
same review; 01 and 02 are done, 04 is folded into 08. 09 (a probe and an
alert on podinfo) makes the Baseline catch an app that does not answer.
