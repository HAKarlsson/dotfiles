-- OCaml language server: opam install ocaml-lsp-server
return {
    cmd = { 'ocamllsp' },
    filetypes = { 'ocaml', 'ocaml.interface', 'ocaml.menhir', 'ocaml.ocamllex', 'dune', 'reason' },
    root_markers = { 'dune-project', 'dune-workspace', '.git' },
}
