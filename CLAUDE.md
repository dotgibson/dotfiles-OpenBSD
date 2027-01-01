# CLAUDE.md — dotfiles-OpenBSD

Project memory for Claude Code, auto-loaded every session. The rules every dotgibson repo
shares are vendored from Core and pulled in here:

@core/CLAUDE.fleet.md

This file says only what is true of this repo.

## What this repo is

The **OS-native layer for OpenBSD**, community tier, terminal only. Packages come from `pkg_add`.

## The rules that bite

- **Never update the base system.** `syspatch` and `sysupgrade` are for the person to run.
- **An unclear name installs nothing.** `ruby` and `lua` have several branches and `w3m` several
  flavours; `pkg_add -I` reports "Ambiguous" and goes on. Write `ruby%4.0`, `w3m--`.
- **`doas`, not `sudo`.** It is in the base system; do not add the sudo package.
- **The base has BSD tools**: no `base64`, `nproc`, `sha256sum` or `stat -c`, no `/proc`, no `ip`.
- **Limits are low** outside the `staff` login class: 512 open files and 128 processes.
- Linux runners test only the links. `test/full-install.sh` in `openbsd.yml` is the real test.

## Where things are

- `bootstrap.sh`, `install/packages.txt`, `os/`, `zsh/`: as in every OS repo
- `scripts/openbsd-pkg.sh`: what one plain command cannot say, and the base reminder
- `test/`: `check-links.sh`, `check-packages.sh`, and `full-install*.sh` (throwaway VMs only)
- `core/`: vendored Core (read-only here)
