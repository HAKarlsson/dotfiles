# HOL4 tools

```sh
bash optional/holbuild.sh
```

## holbuild

`optional/holbuild.sh` builds
[holbuild](https://github.com/HOL-Theorem-Prover/holbuild), the HOL4 build
tool, in `~/.local/src/holbuild` and links it into `~/.local/bin`.
`HOLBUILD_VERSION` in `manifest` selects the release: `latest` for the
newest one, or a tag. Run the script again to update; it rebuilds only when
the release or Poly/ML changed.

## Poly/ML

holbuild needs Poly/ML, so `holbuild.sh` first runs `optional/polyml.sh`. It
builds Poly/ML from source in `~/.local/src/polyml`, installs it into
`~/.local/opt/polyml` and links its programs into `~/.local/bin`.

By default (`holbuild` in `manifest`) it builds the repository and tag the
holbuild release itself builds against, read from
`.github/actions/setup-polyml/action.yml` in the holbuild checkout. This may be
a fork of Poly/ML rather than an official release. To pin another one, set
`POLYML_REPO` and `POLYML_VERSION` in `manifest`.

`poly -v` does not tell a fork's build from the release it is based on, so the
script records the installed repository and tag in
`~/.local/opt/polyml/.source`.

After Poly/ML changes, rebuild your HOL toolchains.
