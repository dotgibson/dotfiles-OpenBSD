#!/usr/bin/env bash
# scripts/openbsd-pkg.sh → ~/.local/bin/openbsd-pkg
# The steps os/openbsd.capabilities cannot say in one plain command.
#
#   openbsd-pkg pending        packages an upgrade would change, one name per line
#   openbsd-pkg cleanup [-I]   remove what nothing needs any more, then `base`
#   openbsd-pkg base           how the base system stands and how to update it
#
# The base system is never changed from here: a patch or a new release can need a reboot.
set -uo pipefail

# pkg_add can work an upgrade out without root and without doing it. It says what would change
# as "name-1.0->1.1: ok", with "other-2.0:" in front when another package asked for it. Exits
# non-zero only when it could not answer.
pending() {
  local out
  out="$(pkg_add -un 2>&1)" || {
    printf '%s\n' "$out" >&2
    return 1
  }
  awk '$NF == "ok" && index($1, "->") {
    sub(/->.*/, "", $1); sub(/^.*:/, "", $1); sub(/-[0-9][^-]*(-[a-z_0-9]*)*$/, "", $1)
    if (!seen[$1]++) print $1
  }' <<<"$out"
}

base() {
  local waiting
  echo "OpenBSD base system: $(uname -r) $(uname -m)"
  if waiting="$(doas syspatch -c 2>&1)"; then
    if [[ -z "$waiting" ]]; then
      echo "  no patches waiting"
    else
      echo "  patches waiting: $(grep -c . <<<"$waiting")"
      echo "  'up' does not install them. When you are ready: doas syspatch"
    fi
  else
    echo "  could not ask for patches: $waiting"
  fi
  echo "  a new release, about every six months: doas sysupgrade"
}

cmd="${1:-}"
(($#)) && shift
case "$cmd" in
pending) pending ;;
cleanup)
  rc=0
  doas pkg_delete -a "$@" || rc=$?
  echo
  base
  exit "$rc"
  ;;
base) base ;;
*)
  echo "usage: openbsd-pkg pending | cleanup [-I] | base" >&2
  exit 2
  ;;
esac
