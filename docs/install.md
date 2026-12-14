# Installer

`install.sh` is run as your normal user with sudo access. If sudo is missing,
install it as root and grant your user sudo access first.

## Packages

The base packages are listed in `scripts/packages.sh`. The installer checks
Debian's package database and runs `sudo apt update` and
`sudo apt install --yes` only when some are missing.

It turns on automatic updates by writing `/etc/apt/apt.conf.d/20auto-upgrades`
(with sudo) when that file is missing or differs.

## Links

Every `dot-*` file is symlinked into your home directory, with `dot-` replaced
by `.`. Existing files at those paths are deleted and replaced by the links,
without a backup, so keep the repository in its installed location.

Links into the repository whose file no longer exists, for example after a
file is removed from the repository, are deleted.

## Setup scripts

After linking, the installer runs every script in `scripts/`. Each one does
nothing when its work is already done, and can be run on its own:

```sh
bash scripts/neovim.sh
```

Scripts that install software from source or upstream releases read the
version from `manifest`. A variable set in the environment overrides the
manifest, for example `NEOVIM_VERSION=<tag> bash scripts/neovim.sh`.
