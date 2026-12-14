# Neovim

## Build

Neovim is built from source because Debian's Neovim is too old for the plugin
manager built into Neovim (`vim.pack`). `scripts/neovim.sh` installs the build
dependencies, builds Neovim in `~/.local/src/neovim` and installs it into
`~/.local`. It does nothing if the version in `manifest` is already
installed.

## Plugins

Plugins are downloaded on the first start of Neovim, at the commits recorded in
`dot-config/nvim/nvim-pack-lock.json`. Update them with `:lua vim.pack.update()`
and commit the changed lockfile.

## Language servers

- **LaTeX:** `scripts/texlab.sh` installs the texlab language server (checksum
  verified) into `~/.local/bin`. texlab builds documents with latexmk on save
  and opens the PDF in zathura. latexmk, a TeX distribution and zathura are not
  installed by these scripts.
- **OCaml:** used when `ocamllsp` is on `PATH`
  (`opam install ocaml-lsp-server`).

## Other

Undo history is kept in `~/.local/state/nvim/undo`.
