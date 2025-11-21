return {
    filetypes = { 'haskell', 'lhaskell' },
    root_markers = { 'hie.yaml', 'stack.yaml', 'cabal.project', '*.cabal', 'package.yaml' },
    cmd = {'haskell-language-server-wrapper', '--lsp'},
    settings = {
        haskell = {
          formattingProvider = 'ormolu',
          cabalFormattingProvider = 'cabalfmt',
        },
    },
}
