# 03 — Migrate Zipkin to helm / replace with Tempo

Status: wontfix — Zipkin and Istio are off
Blocked by: none

Zipkin is a plain manifest (`infrastructure/lib/istio/zipkin.yaml`). Migrate it to helm or replace it with Tempo.

## Comments

2026-12-21 — Closed in the baseline grilling: Zipkin only served Istio, which is off. Tracing comes back with its own Ticket.
