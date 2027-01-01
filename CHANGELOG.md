# Changelog

All notable changes to **dotfiles-OpenBSD** are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

This covers the OpenBSD layer only. The version of Core it carries is in
[`core.lock`](core.lock), and changes to Core are in dotfiles-core's own changelog.

## [Unreleased]

### Added

- **The OpenBSD layer, terminal only.** `./bootstrap.sh` installs the tools OpenBSD packages,
  links the shared configuration and makes zsh the login shell, on OpenBSD 8.0.
- **`up` updates packages and never the base system.** It ends with how many base patches are
  waiting and how to install them; `base-check` shows it.

### Fixed

- **The setup steps no longer replace an existing `/etc/doas.conf`.** The README's command now
  adds its line to the file.
