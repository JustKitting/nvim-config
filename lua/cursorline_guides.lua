local M = {}

local namespace = vim.api.nvim_create_namespace("cursorline_guides")
local marker_group = "CursorLineGuideMarker"

local block_size = 10
local marker_width = 1
local base_color = "#0d0d0d"
local marker_color = "#000000"

local win_matches = {}

local function refresh_highlights()
  vim.api.nvim_set_hl(0, "CursorLine", { bg = base_color })
  vim.api.nvim_set_hl(0, marker_group, { bg = marker_color })
end

local function clear(win, bufnr)
  if bufnr and vim.api.nvim_buf_is_loaded(bufnr) then
    vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)
  end

  if not win then
    return
  end

  local matches = win_matches[win]
  if not matches then
    return
  end

  if vim.api.nvim_win_is_valid(win) then
    for _, id in ipairs(matches) do
      pcall(vim.fn.matchdelete, id, win)
    end
  end

  win_matches[win] = nil
end

local function apply(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end

  local bufnr = vim.api.nvim_win_get_buf(win)

  if not vim.api.nvim_buf_is_loaded(bufnr) then
    return
  end

  if vim.api.nvim_get_option_value("buftype", { buf = bufnr }) == "terminal" then
    clear(win, bufnr)
    return
  end

  if not vim.api.nvim_get_option_value("cursorline", { scope = "local", win = win }) then
    clear(win, bufnr)
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(win)
  local line_nr = cursor[1]

  if line_nr < 1 then
    return
  end

  local line_idx = line_nr - 1

  clear(win, bufnr)

  local line = vim.api.nvim_buf_get_lines(bufnr, line_idx, line_idx + 1, true)[1] or ""
  local line_display_width = vim.fn.strdisplaywidth(line)
  local win_width = vim.api.nvim_win_get_width(win)

  if win_width <= 0 then
    return
  end

  local matches = {}

  for marker_col = block_size, win_width, block_size do
    local block_start = marker_col
    local block_end = marker_col + marker_width - 1

    local text_start = math.max(block_start, 1)
    local text_end = math.min(block_end, line_display_width)

    if text_start <= text_end then
      local length = text_end - text_start + 1
      local id = vim.fn.matchaddpos(marker_group, { { line_nr, text_start, length } }, 200, -1, { window = win })
      table.insert(matches, id)
    end

    if block_end > line_display_width then
      local overlay_start = math.max(block_start, line_display_width + 1)
      local overlay_end = math.min(block_end, win_width)

      if overlay_end >= overlay_start then
        local overlay_len = overlay_end - overlay_start + 1

        vim.api.nvim_buf_set_extmark(bufnr, namespace, line_idx, 0, {
          virt_text = { { string.rep(" ", overlay_len), marker_group } },
          virt_text_pos = "overlay",
          virt_text_win_col = overlay_start - 1,
          hl_mode = "combine",
        })
      end
    end
  end

  if #matches > 0 then
    win_matches[win] = matches
  end
end

function M.refresh(win)
  apply(win or vim.api.nvim_get_current_win())
end

function M.setup(opts)
  opts = opts or {}

  if type(opts.block_size) == "number" and opts.block_size > 0 then
    block_size = math.floor(opts.block_size)
  end

  if type(opts.marker_width) == "number" and opts.marker_width > 0 then
    marker_width = math.max(1, math.floor(opts.marker_width))
  end

  if type(opts.base_color) == "string" and opts.base_color:match("^#%x%x%x%x%x%x$") then
    base_color = opts.base_color
  end

  if type(opts.marker_color) == "string" and opts.marker_color:match("^#%x%x%x%x%x%x$") then
    marker_color = opts.marker_color
  end

  refresh_highlights()

  local group = vim.api.nvim_create_augroup("CursorLineGuides", { clear = true })

  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "WinScrolled", "WinEnter", "BufEnter" }, {
    group = group,
    callback = function()
      vim.schedule(function()
        apply(vim.api.nvim_get_current_win())
      end)
    end,
  })

  vim.api.nvim_create_autocmd({ "ColorScheme" }, {
    group = group,
    callback = function()
      refresh_highlights()
      M.refresh()
    end,
  })

  vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
    group = group,
    callback = function(args)
      local win = args.win
      if not win or win == 0 then
        win = vim.api.nvim_get_current_win()
      end
      clear(win, args.buf)
    end,
  })

  vim.api.nvim_create_autocmd({ "WinClosed" }, {
    group = group,
    callback = function(args)
      local winid = tonumber(args.match)
      if winid then
        clear(winid)
      end
    end,
  })
end

return M
