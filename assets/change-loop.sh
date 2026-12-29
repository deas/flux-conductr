#!/usr/bin/env bash
# The session `make record-change-loop` records into assets/change-loop.cast:
# edit, commit, push, the cluster follows, the Baseline still holds. Runs in
# SESSION_CLONE, a throwaway clone (tools/record-from-clone).
set -euo pipefail

# shellcheck source=assets/recording-lib.sh
. "$(dirname "$0")/recording-lib.sh"

cd "$SESSION_CLONE"
before=$(current_message)
after="release $((${before#release } + 1))"

run "sed -i 's/$before/$after/' $podinfo"
run "git --no-pager diff --color -U1"
run "git commit -qam 'feat(podinfo): $after'"
type_command "make gitea-push"
make gitea-push 2>&1 | only_lines '^==> '
wait_for_stage test apps-podinfo-test "$after" "$(gitea_main)"
printf '\e[1;32mThe cluster runs the change\e[0m\n\n'
sleep 3
run "make test"
sleep 3
