# os/openbsd.zsh — the OpenBSD interactive layer, linked to $ZDOTDIR/80-os.zsh and loaded
# after Core. OpenBSD-only bits: PATH, clipboard names, package aliases, base-system checks.
[[ $- == *i* ]] || return 0

# ── PATH: user-local bins first (Core's `clip` scripts and cargo tools land here) ─
[[ -d "$HOME/.local/bin" && ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin${PATH:+:$PATH}"
[[ -d "$HOME/.cargo/bin" && ":$PATH:" != *":$HOME/.cargo/bin:"* ]] && export PATH="$HOME/.cargo/bin${PATH:+:$PATH}"

# ── clipboard: the muscle-memory names, over Core's cross-OS scripts ──────────
command -v clip       >/dev/null && alias pbcopy='clip'
command -v clip-paste >/dev/null && alias pbpaste='clip-paste'

# ── conveniences ──────────────────────────────────────────────────────────────
# This checkout, wherever it was cloned: the layer is sourced through a symlink into it.
_openbsd_repo="${${(%):-%N}:A:h:h}"
if [[ -d "$_openbsd_repo/os" && -f "$_openbsd_repo/bootstrap.sh" ]]; then
  alias dotsync="cd ${(q)_openbsd_repo}"
else
  alias dotsync='cd "$HOME/dotfiles-OpenBSD"'   # the documented clone path
fi
unset _openbsd_repo

# localip — interface + IPv4 for everything but loopback (there is no `ip` here).
localip() {
  ifconfig -a | awk '/^[a-z]/ { sub(":", "", $1); i = $1 } $1 == "inet" && i !~ /^lo/ { sub("/.*", "", $2); print i, $2 }'
}

# ── privilege: OpenBSD's own doas answers to sudo too ──────────────────────────
command -v sudo >/dev/null 2>&1 || alias sudo='doas'

# ── packages ──────────────────────────────────────────────────────────────────
alias pkgu='doas pkg_add -u'             # packages only, never the base system
alias pkgi='doas pkg_add'
alias pkgs='pkg_info -Q'
alias pkgr='doas pkg_delete'
alias pkgwhat='pkg_info -E'              # which package owns a file
alias pkgfiles='pkg_info -L'             # what a package installed
alias pkginfo='pkg_info'
alias pkgorphans='doas pkg_delete -a'    # remove what nothing needs

# base-check — `up` never updates the base system. Shows the patches waiting for it and how to
# install them. Changes nothing.
alias base-check='openbsd-pkg base'

# ── auto-start/attach tmux for interactive terminals ──────────────────────────
# Skipped inside tmux, in VS Code's terminal, without a TTY, and under the fleet's one
# opt-out, DOTFILES_NO_AUTOTMUX.
if command -v tmux >/dev/null 2>&1 \
   && [[ -z "$TMUX" && -z "${DOTFILES_NO_AUTOTMUX:-}" && -t 1 && "$TERM_PROGRAM" != "vscode" ]]; then
  # Core sets detach-on-destroy off globally; back on for this session, or closing it drops
  # you into another one instead of ending the login.
  _openbsd_tmux_s="${DOTFILES_TMUX_SESSION:-main}"
  tmux attach -t "$_openbsd_tmux_s" \; set-option -t "$_openbsd_tmux_s" detach-on-destroy on 2>/dev/null \
    || tmux new-session -s "$_openbsd_tmux_s" \; set-option -t "$_openbsd_tmux_s" detach-on-destroy on
  unset _openbsd_tmux_s
fi
