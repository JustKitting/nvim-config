require ("nvim-color")
require ("nvim-0-init")
require ("nvim-keybinds")
require ("scripts")
require("cursorline_guides").setup()
require("autosplit").setup()

vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = {"*.dot"},
  callback = function()
    vim.fn.system("~/bin/dot-parser/dot-exe") -- Run dot to generate PDF
  end,
})

vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
  pattern = {"*.rs" },
  callback = function()
    vim.bo.filetype = "rs" 
  end,
})

vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
  pattern = {"*.cls", "*.apex" },
  callback = function()
    vim.bo.filetype = "apex" -- Sets filetype to extension (e.g., cls, apex)
  end,
})

vim.filetype.add({
  extension = {
    cls = "apex",
  },
})

vim.lsp.enable("haskell")
vim.lsp.enable("rust")
vim.lsp.enable("lua")
vim.lsp.enable("apex")
vim.lsp.enable("dot")
vim.lsp.enable("c")
vim.lsp.enable("python")

-- BEGIN LAZY NVIM ---

vim.g.mapleader = " "
vim.g.maplocalleader = "//"

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

-- ZELLIJ SYNC PATH --
 vim.api.nvim_create_autocmd("DirChanged", {
  pattern = "*",
  callback = function()
    vim.fn.execute("!zellij action write-cwd " .. vim.fn.getcwd())
  end,
})

-- FORCE TERMINAL --
-- open sfdx helper in a right-hand terminal split using the built-in :terminal
function _force_toggle()
  -- local file_path = vim.fn.shellescape(vim.fn.expand('%:p'))
  -- local file_name = vim.fn.shellescape(vim.fn.expand('%:t'))
  -- local command = string.format("~/bin/sfdx-shortcut-flake/force %s %s", file_path, file_name)
  local command = string.format("sf org open")
  local terminal_command = "nu -c " .. vim.fn.shellescape(command)
  vim.cmd("rightbelow vsplit")
  local win = vim.api.nvim_get_current_win()
  vim.cmd("terminal " .. terminal_command)
  local buf = vim.api.nvim_get_current_buf()

  vim.api.nvim_create_autocmd("TermClose", {
    buffer = buf,
    once = true,
    callback = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
        end)
      end
    end,
  })
end

function _force_toggle_2()
  local command = string.format("sf org login web --instance-url https://test.salesforce.com --set-default")
  local terminal_command = "nu -c " .. vim.fn.shellescape(command)
  vim.cmd("rightbelow vsplit")
  local win = vim.api.nvim_get_current_win()
  vim.cmd("terminal " .. terminal_command)
  local buf = vim.api.nvim_get_current_buf()

  vim.api.nvim_create_autocmd("TermClose", {
    buffer = buf,
    once = true,
    callback = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
        end)
      end
    end,
  })
end

vim.api.nvim_set_keymap("n", "<leader>fo", "<cmd>lua _force_toggle()<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<leader>fa", "<cmd>lua _force_toggle_2()<CR>", { noremap = true, silent = true })

vim.lsp.start({name = 'llm-ls', cmd = {'llm-ls', '--stdio'}, root_dir = vim.fs.dirname(vim.fs.find({'package.json', '.git'}, {upward = true})[1])})

vim.api.nvim_set_keymap("n", "<leader>ll", "<cmd>! ~/.config/nushell/scripts/refresh.nu <CR> <CR>", { noremap = true, silent = true })

-- Diagnostic hover configuration
local function cursor_position()
  local cursor = vim.api.nvim_win_get_cursor(0)
  return {
    bufnr = vim.api.nvim_get_current_buf(),
    line = cursor[1],
    col = cursor[2],
  }
end

local function same_position(a, b)
  return a and b and a.bufnr == b.bufnr and a.line == b.line and a.col == b.col
end

vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    local pos = cursor_position()
    if same_position(vim.w._diag_last_pos, pos) then
      return
    end

    local diagnostics = vim.diagnostic.get(pos.bufnr, { lnum = pos.line - 1 })
    if vim.tbl_isempty(diagnostics) then
      vim.w._diag_last_pos = nil
      return
    end

    local winid = vim.diagnostic.open_float(nil, {
      focusable = false,
      close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
      border = "rounded",
      source = "always",
      prefix = " ",
      scope = "cursor",
    })

    if winid and winid ~= 0 then
      vim.w._diag_last_pos = pos
    end
  end,
})

vim.api.nvim_create_autocmd({ "CursorMoved", "BufLeave", "InsertEnter" }, {
  callback = function()
    vim.w._diag_last_pos = nil
  end,
})
