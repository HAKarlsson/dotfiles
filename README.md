# Dotfiles

Personal dotfiles for Debian. Rootless Docker is assumed to be configured
separately; when it is installed, the Bash configuration sets `DOCKER_HOST` to
its per-user socket.

## Installation

Run the installer as your normal user with sudo access:

```sh
./install.sh
```

The installer first checks Debian's package database and runs `sudo apt update`
and `sudo apt install --yes` only if required packages are missing. It installs
tmux, fzf, ripgrep, wl-clipboard, Git, curl, CA certificates, Bash completion,
unzip, fontconfig, and GnuPG with terminal pinentry and PC/SC smartcard support. If sudo is missing, install it as root
and grant your user sudo access before running the installer.

Keep the repository in its installed location: `dot-*` files are symlinked into
your home directory. Existing files at those paths are deleted and replaced by
the links, without a backup. Links into the repository whose file no longer
exists, for example after a file is removed from the repository, are deleted.

Application-specific setup lives in `scripts/` and runs after the dotfiles are
linked. GnuPG setup downloads the public key from keys.openpgp.org, checks that
its fingerprint is 9839E5ABAF9D8843EC9BDF2F95D4AD82935C1692 and imports it, which
also merges any updates into a key already in the keyring. It requires an
internet connection. Neovim is built from source
because Debian 13 ships Neovim 0.10, while the configuration uses the plugin
manager built into Neovim 0.12+ (`vim.pack`). `scripts/neovim.sh` installs the
build dependencies (build-essential, cmake, curl, gettext, Git, ninja-build), clones Neovim into `~/.local/src/neovim`, checks out the
pinned tag (`v0.13.0`; override with `NEOVIM_VERSION=vX.Y.Z`) and installs it
into `~/.local`. It does nothing if that version is already installed.
Plugins are downloaded on the first start of Neovim at the commits recorded in
`dot-config/nvim/nvim-pack-lock.json`; update them with
`:lua vim.pack.update()` and commit the changed lockfile.
`scripts/texlab.sh` installs the texlab LaTeX language server (pinned release,
checksum verified) into `~/.local/bin`. texlab builds LaTeX documents with
latexmk on save and opens the PDF in zathura; latexmk, a TeX distribution and
zathura are not installed by these scripts. The OCaml language server is used when
`ocamllsp` is on `PATH` (`opam install ocaml-lsp-server`). Undo history is kept in `~/.local/state/nvim/undo`.

`scripts/fonts.sh` installs the Source Code Pro font used by Alacritty (pinned
Adobe release, checksum verified) into `~/.local/share/fonts`.

Scripts can also be run individually, for example:

```sh
bash scripts/packages.sh
bash scripts/neovim.sh
```
