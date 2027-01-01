#!/usr/bin/env bash
# test/check-packages.sh — is install/packages.txt well-formed, and does every name in it
# still exist in the OpenBSD package repository? Installs nothing.
#
# The duplicate check runs anywhere. Resolution runs on OpenBSD only: the
# openbsd workflow runs it in a virtual machine.
#
# Exit codes: 0 fine (or not OpenBSD) · 1 could not check · 2 a name failed.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1
# shellcheck source=core/lib/ux.sh
source core/lib/ux.sh || exit 1
# shellcheck source=core/lib/bootstrap-lib.sh
source core/lib/bootstrap-lib.sh || exit 1

manifest="${1:-install/packages.txt}"
# The same parser bootstrap.sh uses, so this checks the names that would be installed.
pkgs=()
blib_read_pkgs_into pkgs "$manifest" || exit 1
((${#pkgs[@]})) || {
  echo "$manifest parsed to zero package names" >&2
  exit 1
}
echo "$manifest: ${#pkgs[@]} names"

rc=0
dupes="$(printf '%s\n' "${pkgs[@]}" | sort | uniq -d)"
if [[ -n "$dupes" ]]; then
  printf 'listed twice:\n%s\n' "$dupes" >&2
  rc=2
fi

if [[ "$(uname -s)" != OpenBSD ]]; then
  echo "not OpenBSD: names not looked up (the openbsd workflow does that)"
  exit "$rc"
fi

# Works the whole install out without doing it, and needs no root.
# Its exit status is no help: btop and neovim need a menu helper that a real install would have
# put there first, and without it pkg_add counts them as failed.
out="$(pkg_add -nI "${pkgs[@]}" 2>&1)"
if grep -E "^(Can't find|Ambiguous|Can't install|Couldn't find)" <<<"$out" >&2; then
  echo "Look for a new name with 'pkg_info -Q'" >&2
  exit 2
fi
if grep 'Error in' <<<"$out" | grep -v '@tag .* definition not found' >&2; then exit 2; fi
if ! grep -q ': ok$' <<<"$out"; then
  tail -n 20 <<<"$out" >&2
  echo "pkg_add named no package it could install" >&2
  exit 2
fi
echo "all names resolve"
exit "$rc"
