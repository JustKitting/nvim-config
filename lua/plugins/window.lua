return {
  "yorickpeterse/nvim-window",
  init = function()
    pcall(vim.keymap.del, "n", "S")
    vim.keymap.set("n", "S", function()
      require("lazy").load({ plugins = { "nvim-window" } })
      require("nvim-window").pick()
    end, { desc = "nvim-window: Jump to window", silent = true, noremap = true })
  end,
}
