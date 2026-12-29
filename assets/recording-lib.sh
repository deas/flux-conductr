# shellcheck shell=bash
# Shared by the recorded sessions (assets/*.sh); sourced, not run.

# Called from make, a nested make would print this checkout's path
unset MAKELEVEL MAKEFLAGS MFLAGS

key_delay=0.1
podinfo=apps/apps/podinfo/base/deployment.yaml

kc() { kubectl --context "kind-${KIND_CLUSTER:-flux-conductr}" "$@"; }

type_command() { # <command> [seconds per key] - type it at a prompt
  local i
  printf '\e[1;32m$\e[0m '
  for ((i = 0; i < ${#1}; i++)); do
    printf '%s' "${1:i:1}"
    sleep "${2:-$key_delay}"
  done
  sleep 1
  echo
}

run() { # <command> - type it, then run it
  type_command "$1"
  eval "$1"
  echo
  sleep 2
}

# Record only the lines that match, without color: the full output of some
# targets holds private keys and paths on this machine.
only_lines() { # <extended regex>
  sed -u 's/\x1b\[[0-9;]*m//g' | grep --line-buffered -E "$1" | fold -s -w 98
}

elapsed() { printf '%02d:%02d' $((SECONDS / 60)) $((SECONDS % 60)); }

# The commit the cluster reads
gitea_main() { tools/gitea git ls-remote "$(tools/gitea url)" refs/heads/main | cut -f1; }

# What podinfo's running pod in a stage answers: which commit it runs
stage_message() { # <stage>
  kc get --raw "/api/v1/namespaces/podinfo-$1/services/podinfo:9898/proxy/api/info" 2>/dev/null | jq -r .message
}

stage_revision() { # <Kustomization> - the commit it is Ready at, else nothing
  kc -n flux-system get kustomization "$1" -o json |
    jq -r 'select(any(.status.conditions[]; .type == "Ready" and .status == "True")) | .status.lastAppliedRevision | sub(".*sha1:"; "")'
}

wait_for_stage() { # <stage> <Kustomization> <message> <commit> - until both say so, with a clock
  local start=$SECONDS message revision
  until [ $((SECONDS - start)) -ge 240 ]; do
    message=$(stage_message "$1") revision=$(stage_revision "$2")
    printf '\r\e[K%ss: %s answers "%s"' "$((SECONDS - start))" "$1" "$message"
    if [ "$message" = "$3" ] && [ "$revision" = "$4" ]; then
      echo ", Ready at ${revision:0:7}"
      return
    fi
    sleep 0.5
  done
  echo
  echo "$1 did not follow within 4 minutes" >&2
  return 1
}

current_message() { sed -n 's/.*value: "\(release [0-9]*\)"/\1/p' "$podinfo"; }
