#!/usr/bin/env bash
# The session `make record-promotion` records into assets/promotion.cast:
# podinfo's test stage runs a commit, tools/promote tags it, prod follows,
# and promoting the commit before rolls back. Runs in SESSION_CLONE, a
# throwaway clone (tools/record-from-clone); its two promotion tags stay in
# the cluster's Gitea, and prod ends at the commit it started from.
set -euo pipefail

# shellcheck source=assets/recording-lib.sh
. "$(dirname "$0")/recording-lib.sh"

newest_promotion() { tools/gitea tags | grep '+podinfo ' | sort -V | tail -n 1; }

cd "$SESSION_CLONE"
read -r tag prod_commit <<<"$(newest_promotion)" ||
  { echo "podinfo was never promoted, so there is nothing to roll back to: run 'tools/promote podinfo 1.0.0' once" >&2; exit 1; }
IFS=. read -r major minor _ <<<"${tag#v}"
version=$major.$((minor + 1))
prod_message=$(stage_message prod)
before=$(current_message)
after="release $((${before#release } + 1))"

sed -i "s/$before/$after/" "$podinfo"
git commit -qam "feat(podinfo): $after"
type_command "make gitea-push   # a commit that says \"$after\""
make gitea-push 2>&1 | only_lines '^==> '
test_commit=$(gitea_main)
wait_for_stage test apps-podinfo-test "$after" "$test_commit"
echo
run "tools/promote podinfo $version.0"
wait_for_stage prod podinfo-prod "$after" "$test_commit"
echo
run "tools/promote podinfo $version.1 ${prod_commit:0:7}   # the rollback"
wait_for_stage prod podinfo-prod "$prod_message" "$prod_commit"
printf '\n\e[1;32m%s  promoted and rolled back, by tagging a commit\e[0m\n' "$(elapsed)"
sleep 5
