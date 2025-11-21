vim.g.cornelis_use_global_binary = 1
vim.g.cornelis_max_size = 30
vim.g.cornelis_split_location = 'vertical'
return {
  'isovector/cornelis',
  name = 'cornelis',
  ft = 'agda',
  build = 'stack install',
  dependencies = {'neovimhaskell/nvim-hs.vim', 'kana/vim-textobj-user'},
  version = '*',
}
