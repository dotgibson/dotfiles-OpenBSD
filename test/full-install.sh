#!/bin/sh
# test/full-install.sh — install everything on a throwaway OpenBSD machine and check it.
# Run as root by .github/workflows/openbsd.yml. It creates a user and lets it become root, so
# never run it on a machine you keep; it refuses unless CI says it is one.
set -eu
[ "$(uname -s)" = OpenBSD ] || { echo "OpenBSD only" >&2; exit 1; }
[ "${GITHUB_ACTIONS:-${CI:-}}" = true ] || { echo "throwaway machines only (CI is not set)" >&2; exit 1; }
[ "$(id -u)" = 0 ] || { echo "needs root" >&2; exit 1; }

# README.md's commands for a new machine.
pkg_add -I bash git
echo 'permit nopass :wheel' >/etc/doas.conf
# As the installer makes the first user: in wheel, and in the login class with higher limits.
useradd -m -G wheel -L staff -s /bin/ksh tester

# A copy the user owns, as a clone would be.
cp -R "$(pwd)" /home/tester/dotfiles-OpenBSD
chown -R tester /home/tester/dotfiles-OpenBSD
df -h
rc=0
su -l tester -c 'cd ~/dotfiles-OpenBSD && bash test/full-install-user.sh' || rc=$?
if [ "$(getent passwd tester | cut -d: -f7)" = /usr/local/bin/zsh ]; then
  echo "  ok   zsh is the login shell"
else
  echo "FAIL: zsh is not the login shell: $(getent passwd tester)" >&2
  rc=1
fi
df -h
exit "$rc"
