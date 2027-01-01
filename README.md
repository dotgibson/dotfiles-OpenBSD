<!-- Back to top link -->
<a id="readme-top"></a>

<!-- Project Shields -->
<div align="center"><nobr>

[![dotgibson][dotgibson-shield]][dotgibson-url]<!--
-->[![CI][ci-shield]][ci-url]<!--
-->![Last Commit][lastcommit-shield]<!--
-->[![Contributors][contributors-shield]][contributors-url]<!--
-->[![Forks][forks-shield]][forks-url]<!--
-->[![Stargazers][stars-shield]][stars-url]<!--
-->[![Issues][issues-shield]][issues-url]<!--
-->[![MIT License][license-shield]][license-url]

</nobr></div>

# dotfiles-OpenBSD

The OpenBSD layer of [dotgibson](https://github.com/dotgibson): the same zsh, tmux, Neovim,
prompt and shortcuts as every other machine, installed from OpenBSD's own packages.

> **Community-maintained.** It gets every shared update and is tested on each change, but it is
> not used daily by the author. It is the terminal only: there is no desktop here yet.

Tested on OpenBSD 8.0, on Intel and AMD (amd64). ARM is untested.

## Getting Started

OpenBSD starts without `bash` or `git`, and its `doas` command allows nothing until you say so.
As root:

```sh
pkg_add bash git
echo 'permit persist :wheel' >> /etc/doas.conf
```

The user you made in the installer is already in `wheel`. For another one, with its name in
place of `you`: `usermod -G wheel -L staff you`. The `staff` class raises the limits on open
files and processes, which Neovim and the language servers need.

Log out and back in as yourself, then:

```sh
git clone https://github.com/dotgibson/dotfiles-OpenBSD ~/dotfiles-OpenBSD
cd ~/dotfiles-OpenBSD
./bootstrap.sh
```

It installs the packages, links the configuration and makes zsh your login shell. Open a new
terminal, then run `core-doctor` to check it. It is safe to run again. `--dry-run` shows
everything it would do and changes nothing; `--links-only` skips the packages.

## Updating

`up` updates your **packages** and never the OpenBSD base system, which can need a reboot. It
ends by saying how many base patches are waiting and which command installs them.
`base-check` says the same at any time.

`maint-install` sets up the daily maintenance job, through cron. It does not upgrade system
packages here.

## What is different on OpenBSD

- OpenBSD packages fewer of the newer tools. Left out: `zoxide`, `yazi`, `lazygit`, `dust`,
  `procs`, `sd`, `tealdeer`, `glow`, `gum`, `xh`, `doggo`, `jc`, `jnv`, `ast-grep`, `ouch`,
  `gping`, `viddy`, `carapace`, `git-absorb`, `sesh`, `watchexec`, `mise` and 1Password's `op`.
  The shared configuration works without them.
- The package `yq` is a different program with the same name, so it is left out too.
- `doas` does what `sudo` does elsewhere, and typing `sudo` runs it.
- tmux is the one in the base system. It reads only `~/.tmux.conf`, so the installer links that to
  the same configuration.
- OpenBSD names Ruby after its version (`ruby40`), so the installer links plain `ruby` and `gem`
  in `~/.local/bin`.
- Languages and Neovim's language servers come from packages. `clangd` is large, so it is listed
  but switched off in `install/packages.txt`.

## What is in this layer

- `bootstrap.sh`: installs the packages and links everything
- `install/packages.txt`: the package list
- `os/openbsd.zsh`: package shortcuts, tmux on login ([the list](aliases.md))
- `os/openbsd.capabilities`: how Core's `up` and `core-doctor` work here
- `scripts/openbsd-pkg.sh`: which updates are waiting, and the base system reminder
- `test/`: `gmake test` runs anywhere; `test/full-install.sh` runs in an OpenBSD virtual machine
- `core/`: the shared layer, vendored from
  [dotfiles-core](https://github.com/dotgibson/dotfiles-core). Never edit it here; it arrives
  as a pull request with each Core release

`gmake help` lists the local checks. The Makefile needs GNU make, which OpenBSD calls `gmake`.

## License

MIT. See [`LICENSE`](LICENSE).

<!-- Markdown Links & Images -->
[dotgibson-shield]: https://img.shields.io/github/v/release/dotgibson/dotfiles-core?style=plastic&label=dotgibson&labelColor=181717&logo=data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAIAAAD8GO2jAAAF1klEQVR4nLSWbUxT7RnHr9PT09MXSltaoC9QXkqR16Iwhb0Iw8VYYE7jPri5aBaZzpmFZbpolpn4QeMyM%2BM%2B7MVt0Q9LNJIlxCzqxGWS6aKAig51vBQKIi3QltpCS0%2Fbc879pD1N3%2Bnz4fG5Pl2977v%2F331d131f5%2BZrddWQZAgAgy9uCRlefICzT6GeIsP%2FXF15kahmu9JglGmLRQoRQdIQWgu77BuWGe%2Fo%2BOqym8odApaWomTT1%2Bl2HqirahaTuJ9kQMggkgYhDRGfRiQDZBi9fuf52%2BD7l1b3ZhRcmq%2FMnBHmibuO7fvWoTalVoDjQRwL8RGgEOtzB0MbtBDnkRjGR0AgTK%2BQfNukr1LKXlhXKZpJSxTKGoFSq9vf16tQ8%2FiEh094Vu0L449mLGMup20DRWuFYVCiFm%2BvU36nTbOlMB%2BnCDxIOBzhvv6nFpc3TS0dUKDRHzh1Jk9O8wlPYN326Oa%2FJobnN8shAOxqKjrdXa8WSnGKWPewR%2FuHLG5P8oKUFJHi%2FH19F6UKEQ%2BnbJap27%2B%2BtWR15VAHgLkV%2F%2F0xW6OuQCfNE4PgmyX6f0xZKYbJDuj43lmtoYqHU%2FaZdwNXr4eoUG51zqgw%2B%2FCtrbm0UCeRynBhqVj2YC4RNC%2FuqStbKkydAODzeO7%2B6QYTpnOIYgB729R729RY9DAGafb0wDOHLwAA5vKK1mJNFoCpsxeLLn%2Fy91uU359719%2FfVXL%2BSM35IzU9rcXciCcQujz0imOfbGhOB0jkGo2hFQBW7Quzr0Zzq6vyBT%2FuKY%2BHErfBmQWLK1Lhr6l1OkleCqC0poPb%2FuTwv3OrA8DPDhgkokgLmLX77o86kqcGJmaj5xjr1JWlAAr1Js75MDEGAAI%2B1mvWX%2F1JY29XmYDPS5ZoNsrM24si1xSh3%2FRbGBYlz%2F73g41ztqliqYv1onyVHgDocMjjXASAKycavlqnZBHa2ajcasjv%2B8MbAPhRV9nI5MezB41crIPPHWOW9Gtl9XhDDCMCokIqSwGQ4shvyucFhEQCnqlSdm9k%2BdKt6XM%2FqO7aof7t8YbIIW5SHdpVIhUTAOAP0L8bmM3MHgJwByidQCgnhSmAqOEYnQ8AgRBr%2FuUzKsgggIs3pyVCfkeTCgAmFtaNOgm39C%2F3511r2W8JYvIAJbIaAwQ3vKAEoVgRaTQIBYKxqxgMs6euvdUXiQDgeHd5rV7K1fb2kC2rOgaYghQBMJ5grI3HUGuuhQiNIOWq8sy%2FLTgCKplgT0ZtCyprWw7%2FvKCyNr6yQqYg8cim59a9KQDnwv84R1%2F99UwAzsMya4vxeOYLN7YePGG%2BcAPjxXS%2BoavknFfOlRTAh8nHKNqLa1v2ZwK6dxQZtHk5ahu3%2FcYmLsoh%2B%2FsUgN%2BztDQzEvkYFBurGnan%2FS1%2B1P98L1FbxLIPzh193X%2FtwbmjiGUBYHd5nVFRCABPlxdtfh%2B3LHGKxof%2Bqo90C6yj58yi9Tm1kWjr94ZXsGhTuDuynAx2z0245yY4X06Kf9HWFd0N%2BuPbsUR64%2B3a57Erig2qIoOIlJSUNE69GWTZRFufXvRNL%2Fo2ywyJE1fMP6xWqHBEP5yfvP7%2FbAAAsFufG01mkVCqkGvLyrbNTD2mw9kfDckmE0oudx9rUZfhiF5Zd%2F%2F00QDF0NkBTJhanB3e0riHJIRKhXarqWfdu%2Bx0WnOot1ftuNR90lhQzEO0L7B2YvCm3b%2BWNI%2ByffSLq757%2BPcquYaIvBtgdcXycuzO9MzTFdccd9IwDNMVlDaXbzPXtxsVhQRDEQzl8i6d%2Buf12Y%2BONDVMo6vOfHWJxHLz3l811u8WAEZABCNAAHSI8n8k2HABKRJjLJ8JECxFMAE%2BHXhiGb7yn35vcCNDKVsEcSuv%2BEpn%2B7Etla0CwAQIOBLBhrkt85kAnwm8mX95e%2FTOa9vUZiIxQI43r0Kura9uN5SYNMoyuVDGZ2nK73C65iy28Rezo44152bSKYAvz3ifVA1lDn0WAAD%2F%2F%2FWvXexgMwqgAAAAAElFTkSuQmCC
[dotgibson-url]: https://github.com/dotgibson/dotfiles-core/releases/latest
[ci-shield]: https://img.shields.io/github/check-runs/dotgibson/dotfiles-OpenBSD/main?style=plastic&logo=githubactions&logoColor=white&label=CI
[ci-url]: https://github.com/dotgibson/dotfiles-OpenBSD/actions?query=branch%3Amain
[lastcommit-shield]: https://img.shields.io/github/last-commit/dotgibson/dotfiles-OpenBSD?branch=main&style=plastic&logo=git&logoColor=white
[contributors-shield]: https://img.shields.io/github/contributors/dotgibson/dotfiles-OpenBSD.svg?style=plastic&logo=github
[contributors-url]: https://github.com/dotgibson/dotfiles-OpenBSD/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/dotgibson/dotfiles-OpenBSD.svg?style=plastic&logo=github
[forks-url]: https://github.com/dotgibson/dotfiles-OpenBSD/network/members
[stars-shield]: https://img.shields.io/github/stars/dotgibson/dotfiles-OpenBSD.svg?style=plastic&logo=github
[stars-url]: https://github.com/dotgibson/dotfiles-OpenBSD/stargazers
[issues-shield]: https://img.shields.io/github/issues/dotgibson/dotfiles-OpenBSD?style=plastic&logo=github
[issues-url]: https://github.com/dotgibson/dotfiles-OpenBSD/issues
[license-shield]: https://img.shields.io/github/license/dotgibson/dotfiles-OpenBSD.svg?style=plastic
[license-url]: https://github.com/dotgibson/dotfiles-OpenBSD/blob/main/LICENSE
