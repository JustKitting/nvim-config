vim.keymap.set("n", "<leader>i", "<cmd>AerialOpen float<CR>")
return {
  'stevearc/aerial.nvim',
  opts = {},
  -- Optional dependencies
  dependencies = {
     "nvim-treesitter/nvim-treesitter",
     "nvim-tree/nvim-web-devicons"
  },
  config = function()
    require("aerial").setup({
      backends = { "treesitter", "lsp"},
      extensions = {},
      on_complete = {
        function()
        end,
      },
    })
   end
}
