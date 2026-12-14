# Dotfiles

Personal dotfiles and setup scripts for a Debian desktop running GNOME:
Bash, tmux, Git, GnuPG, Neovim, Alacritty and Firefox, plus optional
Docker, HOL4 and backup tooling.

## Install

Run as your normal user, with sudo access:

```sh
./install.sh
```

The installer installs the base packages, links the dotfiles into your home
directory and runs the setup scripts. It can be run again at any time.

> [!WARNING]
> Files already at a linked path are replaced without a backup. Keep the
> repository where you cloned it: the links point into it.

## Layout

| Path | Contents |
|---|---|
| `dot-*` | Dotfiles, linked into `~` (`dot-bashrc` → `~/.bashrc`, `dot-config/…` → `~/.config/…`). |
| `scripts/` | Setup run by the installer: packages, GnuPG, Neovim, texlab, fonts, Firefox, GNOME. Each can also be run on its own. |
| `optional/` | Setup run by hand: Docker, holbuild with Poly/ML, restic backups. |
| `manifest` | Versions of the software built from source or downloaded from upstream releases. |
| `docs/` | Details on each part. |

## Updating

- **Dotfiles:** pull, then run `./install.sh` again.
- **Software from source or releases:** change its version in
  `manifest` and run its script again.
- **Neovim plugins:** `:lua vim.pack.update()` in Neovim, then commit
  `dot-config/nvim/nvim-pack-lock.json`.

## Documentation

- [Installer](docs/install.md): packages, automatic updates, how links are managed
- [GnuPG and SSH](docs/gnupg.md): key import, gpg-agent as the SSH agent
- [Neovim](docs/neovim.md): build, plugins, language servers, LaTeX
- [Desktop](docs/desktop.md): GNOME shortcuts, Alacritty, fonts, Firefox
- [Docker](docs/docker.md): rootless Docker
- [HOL4 tools](docs/hol.md): holbuild and Poly/ML
- [Backups](docs/backup.md): restic to Scaleway Object Storage
