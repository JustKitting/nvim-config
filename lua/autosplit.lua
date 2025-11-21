-- ~/.config/nvim/lua/autosplit.lua
local M = {}

local function autosplit(args)
  local filename = args.args
  local count = args.count  -- -1 if no count, but from attributes count=0, probably 0

  local cur_win = vim.api.nvim_get_current_win()
  local win_h = vim.api.nvim_win_get_height(cur_win)
  local win_w = vim.api.nvim_win_get_width(cur_win)

  local base_cmd = (filename ~= '') and "split" or "new"

  -- Decide direction
  local is_vertical = M.config.split == "auto" and win_w > 2 * M.config.min_win_width

  -- Calculate size: if no count (or 0), half of current window
  local size = (count > 0) and count or math.floor((is_vertical and win_w or win_h) / 2)
  local size_str = tostring(size)

  -- Build full command string
  local cmd_str = "belowright " .. size_str .. (is_vertical and "v" or "") .. base_cmd
  if filename ~= '' then
    cmd_str = cmd_str .. " " .. filename
  end

  -- Execute
  vim.cmd(cmd_str)
end

function M.setup(options)
  local default_opts = {
    split = "auto",
    min_win_width = 80,
  }
  M.config = vim.tbl_extend('keep', options or {}, default_opts)

  local attrs = {
    desc = 'lua require("autosplit").autosplit',
    complete = "file",
    nargs = "?",
    count = 0,  -- Allows :10Split for size 10
  }
  vim.api.nvim_create_user_command("Split", autosplit, attrs)
  vim.api.nvim_create_user_command("Sp", autosplit, attrs)
end

return M
