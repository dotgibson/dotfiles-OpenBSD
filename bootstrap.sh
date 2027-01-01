#!/usr/bin/env bash
# dotfiles-OpenBSD/bootstrap.sh
# ──────────────────────────────────────────────────────────────────────────────
# Provision a OpenBSD box from binary packages and wire up the dotfiles. Idempotent, safe
# to re-run. This is the OS-NATIVE layer; Core (zsh/tmux/nvim/git) is vendored under core/.
#
# SHAPE: this file DECLARES what it is and DEFINES the hooks that are OpenBSD's, then hands
# over to Core's bootstrap driver, blib_main (core/lib/bootstrap-lib.sh): the flag loop, the
# escalator, the sudo keepalive, the Core symlinks, the os/ overlays, the ~/.zshrc loader,
# the login shell and the closing report all run from that one definition.
#
# BEFORE THE FIRST RUN: OpenBSD has no bash and no git, and its doas allows nothing until it is
# set up. README.md ("Getting Started") has the root commands.
# ──────────────────────────────────────────────────────────────────────────────
# `-E` so the ERR trap below fires inside functions too.
set -eEuo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
# zsh/zshenv.zsh points every new shell here, so .zshrc has to land here too, whatever the
# shell running this exports.
export ZDOTDIR="$CONFIG/zsh"

# ── what this bootstrap IS (read by blib_main) ────────────────────────────────
# shellcheck disable=SC2034  # read by the vendored driver, which shellcheck cannot see
BOOTSTRAP_NAME="OpenBSD"
# shellcheck disable=SC2034
BOOTSTRAP_OS=openbsd
# doas is in the base system, and the capabilities file names it.
# shellcheck disable=SC2034
BOOTSTRAP_SU_PREFER=doas
# A package that did not install is exit 1: a skipped name is a rename or a drop.
# shellcheck disable=SC2034
BOOTSTRAP_STRICT_DEFAULT=1
# shellcheck disable=SC2034
BLIB_STRICT_WHY="a package that did not install is exit 1 here, always"

# shellcheck disable=SC2329  # the hooks below are called by the vendored driver
bootstrap_usage() {
  cat <<'USAGE'
bootstrap.sh — provision a OpenBSD box and wire up dotfiles.

  ./bootstrap.sh                 full: packages + symlinks + zsh as the login shell
  ./bootstrap.sh --links-only    just (re)create symlinks (no packages)
  ./bootstrap.sh --dry-run       preview EVERYTHING, change nothing

Needs bash and git, and doas set up, first; README.md has the root commands.

Exit codes: 0 wired and every install completed · 1 wired, but something did not
  install (listed above the exit line) · 2 usage.
USAGE
}

# ── vendored core/ present? (inline: can't source a lib out of core/ before this) ─
for _req in core/zsh/loader.zsh core/lib/ux.sh core/lib/bootstrap-lib.sh; do
  [[ -e "$DOTFILES/$_req" ]] || {
    echo "vendored core/ missing or incomplete (need $_req) — run make sync in dotfiles-core" >&2
    exit 1
  }
done
unset _req
# shellcheck source=core/lib/ux.sh
source "$DOTFILES/core/lib/ux.sh"
# shellcheck source=core/lib/bootstrap-lib.sh
source "$DOTFILES/core/lib/bootstrap-lib.sh"

# Fail loud and located. The BASH_SUBSHELL guard matters: `-E` carries the trap into
# substitutions, where a `read` returning 1 at EOF is normal. A `return N` is the driver
# handing its verdict up, and it has already said why.
_bootstrap_err() {
  local rc="$1" line="$2" cmd="$3"
  ((BASH_SUBSHELL > 0)) && return 0
  [[ "$cmd" == return* ]] && return 0
  blib_warn "bootstrap FAILED (exit $rc) at ${BASH_SOURCE[0]}:${line}: ${cmd}"
  exit "$rc"
}
trap '_bootstrap_err "$?" "$LINENO" "$BASH_COMMAND"' ERR

# ── guard ─────────────────────────────────────────────────────────────────────
# Only a run that would INSTALL needs OpenBSD. Links and previews are allowed anywhere, so
# `make test` proves the wiring on the Linux runner too.
# shellcheck disable=SC2329
bootstrap_guard() {
  [[ "$(uname -s)" == OpenBSD ]] && return 0
  if ((BLIB_LINKS_ONLY)) || _blib_dry; then
    blib_warn "this is not OpenBSD — going on, because this run installs nothing"
    return 0
  fi
  echo "This bootstrap targets OpenBSD; uname says $(uname -s)." >&2
  exit 1
}

# ── the package list ──────────────────────────────────────────────────────────
# blib_read_pkgs_into, not mapfile over a process substitution: that would lose the read's
# exit status and turn a missing list into an empty one.
PKGS=()
_openbsd_packages() {
  blib_read_pkgs_into PKGS "$DOTFILES/install/packages.txt" || exit 1
  ((${#PKGS[@]})) || {
    blib_warn "no packages parsed from $DOTFILES/install/packages.txt — refusing to continue"
    exit 1
  }
}

# shellcheck disable=SC2329
bootstrap_check() {
  _blib_dry || return 0
  _openbsd_packages
  blib_say "would install ${#PKGS[@]} packages with pkg_add: ${PKGS[*]}"
}

# shellcheck disable=SC2329
bootstrap_provision() {
  _openbsd_packages
  # No full upgrade here, and never the base system: updating is `up`'s job.
  blib_say "packages (${#PKGS[@]} from install/packages.txt)"
  local log rc=0 line
  log="$(mktemp "${TMPDIR:-/tmp}/openbsd-packages.XXXXXX")" || exit 1
  blib_priv pkg_add -I "${PKGS[@]}" 2>&1 | tee "$log" || rc=$?
  # pkg_add installs what it can, so its exit status does not say what is missing. Its
  # messages do.
  while IFS= read -r line; do
    blib_note_fail "packages: $line"
    rc=0
  done < <(grep -E "^(Can't find|Ambiguous|Can't install|Couldn't find)" "$log")
  ((rc == 0)) || blib_note_fail "packages: pkg_add exited $rc (its last words are above)"
  rm -f "$log"
}

# ── this repo's own links ─────────────────────────────────────────────────────
# shellcheck disable=SC2329
bootstrap_wire_post_loader() {
  if blib_want zsh; then
    blib_link "$DOTFILES/zsh/zshenv.zsh" "$HOME/.zshenv"
    blib_link "$DOTFILES/zsh/zprofile.zsh" "$CONFIG/zsh/.zprofile"
  fi
  # The base system's tmux reads ~/.tmux.conf only, never ~/.config/tmux.
  if blib_want tmux; then blib_link "$DOTFILES/core/tmux/tmux.conf" "$HOME/.tmux.conf"; fi
  # What os/openbsd.capabilities runs by name.
  blib_link "$DOTFILES/scripts/openbsd-pkg.sh" "$HOME/.local/bin/openbsd-pkg"
  _openbsd_plain_names
}

# _openbsd_plain_names — OpenBSD names an interpreter after its version (ruby40, gem40).
# So the newest of each gets its plain name in ~/.local/bin, unless the system has one.
# shellcheck disable=SC2329
_openbsd_plain_names() {
  local name f newest
  for name in ruby gem irb bundle python3; do
    [[ -x "/usr/local/bin/$name" ]] && continue
    newest=""
    for f in "/usr/local/bin/$name"[0-9][0-9] "/usr/local/bin/$name".[0-9][0-9]; do
      [[ -x "$f" ]] && newest="$f"
    done
    [[ -n "$newest" ]] && blib_link "$newest" "$HOME/.local/bin/$name"
  done
  return 0
}

# shellcheck disable=SC2329
bootstrap_closing() { # <degraded 0|1>
  # shellcheck disable=SC2034  # read by the driver's closing line
  BLIB_NEXT_HINT="open a new shell or: exec zsh — then verify with:  core-doctor"
  return 0
}

blib_main "$@"
