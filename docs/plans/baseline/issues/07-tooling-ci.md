# 07 — Tooling and CI: mise only

Status: ready-for-agent
Blocked by: none

Retire `flake.nix`, `flake.lock`, `devenv.local.sample.nix` and the direnv
hint; mise pins `kubectl`, `gh`, Go and the rest. Remove the `update-flux`
workflow (ADR 0002). Check `pr.yml` and `test.yaml` still run.

Done when: `make fmt`, `make lint` and `make validate` pass from mise tools only.
