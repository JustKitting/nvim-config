local M = {}

local state = {
  float_buf = nil,
  float_win = nil,
  job = nil,
  response_text = '',
  pending = false,
  old_mapping = nil,
  mapping_active = false,
  sse_partial = '',
  stderr_buffer = '',
  cursor_autocmds = nil,
  suppress_cursor = false,
}

local function kill_job()
  if not state.job then
    return
  end
  pcall(function()
    state.job:kill(15)
  end)
  state.job = nil
end

local clear_cursor_autocmds
local attach_cursor_autocmds

local function restore_ctrl_n()
  if not state.mapping_active then
    return
  end
  pcall(vim.keymap.del, 'n', '<C-n>')
  if state.old_mapping then
    local opts = {
      remap = state.old_mapping.noremap == 0,
      silent = state.old_mapping.silent == 1,
      expr = state.old_mapping.expr == 1,
      nowait = state.old_mapping.nowait == 1,
      script = state.old_mapping.script == 1,
    }
    if state.old_mapping.desc then
      opts.desc = state.old_mapping.desc
    end
    if state.old_mapping.buffer == 1 then
      opts.buffer = true
    end
    if state.old_mapping.callback then
      vim.keymap.set('n', '<C-n>', state.old_mapping.callback, opts)
    elseif state.old_mapping.rhs and state.old_mapping.rhs ~= '' then
      vim.keymap.set('n', '<C-n>', state.old_mapping.rhs, opts)
    end
  end
  state.old_mapping = nil
  state.mapping_active = false
end

local function close_float()
  if state.float_win and vim.api.nvim_win_is_valid(state.float_win) then
    pcall(vim.api.nvim_win_close, state.float_win, true)
  end
  if state.float_buf and vim.api.nvim_buf_is_valid(state.float_buf) then
    pcall(vim.api.nvim_buf_delete, state.float_buf, { force = true })
  end
  state.float_win = nil
  state.float_buf = nil
end

local function reset_state()
  kill_job()
  close_float()
  restore_ctrl_n()
  clear_cursor_autocmds()
  state.response_text = ''
  state.pending = false
  state.sse_partial = ''
  state.stderr_buffer = ''
  state.suppress_cursor = false
  state.insert_row = nil
end

clear_cursor_autocmds = function()
  local ids = state.cursor_autocmds
  if not ids then
    return
  end
  for _, id in ipairs(ids) do
    pcall(vim.api.nvim_del_autocmd, id)
  end
  state.cursor_autocmds = nil
end

local function cursor_moved()
  if state.suppress_cursor then
    return
  end
  if not (state.float_win and vim.api.nvim_win_is_valid(state.float_win)) then
    clear_cursor_autocmds()
    return
  end
  clear_cursor_autocmds()
  vim.schedule(reset_state)
end

attach_cursor_autocmds = function()
  if state.cursor_autocmds then
    return
  end
  local ids = {}
  ids[#ids + 1] = vim.api.nvim_create_autocmd('CursorMoved', { callback = cursor_moved })
  ids[#ids + 1] = vim.api.nvim_create_autocmd('CursorMovedI', { callback = cursor_moved })
  state.cursor_autocmds = ids
end

local function ensure_float()
  if state.float_buf and vim.api.nvim_buf_is_valid(state.float_buf) and state.float_win and vim.api.nvim_win_is_valid(state.float_win) then
    attach_cursor_autocmds()
    return
  end

  state.float_buf = vim.api.nvim_create_buf(false, true)
  local opts = {
    relative = 'cursor',
    row = 1,
    col = 0,
    width = math.min(80, math.max(40, math.floor(vim.o.columns * 0.4))),
    height = 1,
    style = 'minimal',
    border = 'rounded',
    focusable = false,
    zindex = 200,
  }
  state.float_win = vim.api.nvim_open_win(state.float_buf, false, opts)
  vim.api.nvim_buf_set_option(state.float_buf, 'filetype', 'markdown')
  vim.api.nvim_buf_set_lines(state.float_buf, 0, -1, false, { 'Waiting for response...' })
  attach_cursor_autocmds()
end

local function update_float()
  if not (state.float_buf and vim.api.nvim_buf_is_valid(state.float_buf)) then
    return
  end

  local lines = {}
  if state.response_text ~= '' then
    lines = vim.split(state.response_text, '\n', { plain = true })
  end
  if #lines == 0 then
    lines = { 'Waiting for response...' }
  end

  local max_width = 0
  for _, line in ipairs(lines) do
    local width = vim.fn.strdisplaywidth(line)
    if width > max_width then
      max_width = width
    end
  end
  max_width = math.max(20, math.min(max_width + 2, math.floor(vim.o.columns * 0.8)))
  local height = math.min(#lines, math.floor(vim.o.lines * 0.5))
  if height < 1 then
    height = 1
  end

  if state.float_win and vim.api.nvim_win_is_valid(state.float_win) then
    vim.api.nvim_win_set_config(state.float_win, {
      relative = 'cursor',
      row = 1,
      col = 0,
      width = max_width,
      height = height,
    })
  end
  vim.api.nvim_buf_set_lines(state.float_buf, 0, -1, false, lines)
end

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = 'AI Stream' })
end

local function ensure_ctrl_n()
  if state.mapping_active then
    return
  end
  local existing = vim.fn.maparg('<C-n>', 'n', false, true)
  if existing and existing.lhs ~= '' then
    state.old_mapping = existing
  else
    state.old_mapping = nil
  end
  vim.keymap.set('n', '<C-n>', function()
    if state.response_text == '' then
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-n>', true, false, true), 'n', false)
      return
    end
    local text = state.response_text
    vim.fn.setreg('"', text, 'v')
    pcall(vim.fn.setreg, '*', text, 'v')
    pcall(vim.fn.setreg, '+', text, 'v')
    notify('Response copied to clipboard.', vim.log.levels.INFO)
    vim.schedule(reset_state)
  end, { silent = true, desc = 'Accept streamed response' })
  state.mapping_active = true
end

local function handle_sse_line(line)
  if line == '' then
    return false, false
  end

  local payload = line:match('^data:%s*(.*)')
  local changed = false
  local should_close = false

  if payload then
    if payload == '[DONE]' then
      return false, true
    end

    local ok, decoded = pcall(vim.json.decode, payload)
    if ok and type(decoded) == 'table' then
      if type(decoded.choices) == 'table' then
        local show_reasoning = vim.g.ai_assist_show_reasoning
        for _, choice in ipairs(decoded.choices) do
          local delta = choice.delta
          if type(delta) == 'table' then
            local content = delta.content
            if type(content) == 'string' and content ~= '' then
              state.response_text = state.response_text .. content
              changed = true
            end
            if show_reasoning and type(delta.reasoning_content) == 'string' and delta.reasoning_content ~= '' then
              state.response_text = state.response_text .. delta.reasoning_content
              changed = true
            end
          end

          local message = choice.message
          if type(message) == 'table' and type(message.content) == 'string' and message.content ~= '' then
            state.response_text = state.response_text .. message.content
            changed = true
          end

          if choice.finish_reason and choice.finish_reason ~= vim.NIL then
            should_close = true
          end
        end
      else
        local content = decoded.content
        if type(content) == 'string' and content ~= '' then
          state.response_text = state.response_text .. content
          changed = true
        end
        if decoded.stop then
          should_close = true
        end
      end
    else
      state.response_text = state.response_text .. payload
      changed = true
    end
    return changed, should_close
  end

  state.response_text = state.response_text .. line
  return true, false
end

local function consume_chunk(chunk)
  if chunk == nil then
    if state.sse_partial ~= '' then
      local line_changed, stop = handle_sse_line(state.sse_partial:gsub('\r$', ''))
      state.sse_partial = ''
      return line_changed, stop
    end
    return false, false
  end

  state.sse_partial = state.sse_partial .. chunk
  local changed = false
  local should_close = false

  while true do
    local newline = state.sse_partial:find('\n', 1, true)
    if not newline then
      break
    end
    local line = state.sse_partial:sub(1, newline - 1)
    state.sse_partial = state.sse_partial:sub(newline + 1)
    line = line:gsub('\r$', '')
    local line_changed, stop = handle_sse_line(line)
    if line_changed then
      changed = true
    end
    if stop then
      should_close = true
    end
  end

  return changed, should_close
end

local function get_visual_selection()
  local mode = vim.fn.visualmode()
  if not mode or mode == '' then
    return '', nil, nil
  end

  local backup_v = vim.fn.getreg('v')
  local backup_v_type = vim.fn.getregtype('v')
  local backup_default = vim.fn.getreg('"')
  local backup_default_type = vim.fn.getregtype('"')

  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local start_row = start_pos[2]
  local end_row = end_pos[2]
  if start_row == 0 or end_row == 0 then
    start_row, end_row = nil, nil
  end

  vim.cmd('noa normal! "vy')

  local text = vim.fn.getreg('v') or ''
  vim.fn.setreg('v', backup_v, backup_v_type)
  vim.fn.setreg('"', backup_default, backup_default_type)

  if text:sub(-1) == '\n' then
    text = text:sub(1, -2)
  end
  local min_row, max_row
  if start_row and end_row then
    if start_row < end_row then
      min_row, max_row = start_row, end_row
    else
      min_row, max_row = end_row, start_row
    end
  end
  return text, min_row, max_row
end

local function current_doc_type()
  local ok, filetype = pcall(function()
    return vim.api.nvim_buf_get_option(0, 'filetype')
  end)
  if not ok or not filetype or filetype == '' then
    return 'plain text'
  end
  return filetype
end

local function build_messages(line)
  local messages = {}
  local system_prompt = vim.g.ai_assist_system_prompt
  local doc_type = current_doc_type()
  local doc_instruction = string.format(
    'You are operating inside a Neovim buffer whose document/file type is "%s". Craft your entire reply so it can be pasted directly into a %s document without introducing syntax, compilation, or formatting errors. Prefer that doc type\'s native comment syntax for explanations and ensure any code you emit is valid for that doc type. If the doc type has no dedicated comment style, answer in the safest plain text that the document can accept.',
    doc_type,
    doc_type
  )
  if type(system_prompt) == 'string' and system_prompt ~= '' then
    doc_instruction = system_prompt .. '\n\n' .. doc_instruction
  end
  table.insert(messages, { role = 'system', content = doc_instruction })
  table.insert(messages, { role = 'user', content = line })
  return messages
end

local function start_stream(line)
  local payload = {
    stream = true,
    messages = build_messages(line),
  }
  local model = vim.g.ai_assist_model or vim.env.AI_ASSIST_MODEL
  if type(model) == 'string' and model ~= '' then
    payload.model = model
  end

  local body = vim.json.encode(payload)
  local args = {
    'curl',
    '--no-buffer',
    '-sS',
    '-N',
    '-X', 'POST',
    'http://127.0.0.1:8081/v1/chat/completions',
    '-H', 'Content-Type: application/json',
    '-H', 'Accept: text/event-stream',
    '-d', body,
  }

  state.job = vim.system(args, {
    text = false,
    stdout = function(err, data)
      if err then
        vim.schedule(function()
          notify('Stream error: ' .. err, vim.log.levels.ERROR)
          reset_state()
        end)
        return
      end

      local changed, stop = consume_chunk(data)
      if changed then
        vim.schedule(update_float)
      end
      if stop then
        vim.schedule(function()
          state.pending = false
          update_float()
        end)
      end
    end,
    stderr = function(_, data)
      if data then
        state.stderr_buffer = state.stderr_buffer .. data
      end
    end,
  }, function(result)
    vim.schedule(function()
      if state.job then
        state.job = nil
      end
      state.pending = false
      if result.code ~= 0 and state.response_text == '' then
        local message = 'curl exited with code ' .. tostring(result.code)
        if state.stderr_buffer ~= '' then
          message = message .. ': ' .. state.stderr_buffer:gsub('%s+$', '')
        end
        notify(message, vim.log.levels.ERROR)
        reset_state()
        return
      end
      local changed, _ = consume_chunk(nil)
      if changed then
        update_float()
      end
    end)
  end)
end

local function begin_request(text, empty_message, suppress_first_move)
  if state.pending then
    notify('A request is already running.', vim.log.levels.WARN)
    return
  end

  if not text or text:gsub('%s+', '') == '' then
    notify(empty_message or 'Nothing selected to send.', vim.log.levels.WARN)
    return
  end

  if vim.fn.executable('curl') == 0 then
    notify('curl not found on PATH.', vim.log.levels.ERROR)
    return
  end

  reset_state()

  if suppress_first_move then
    state.suppress_cursor = true
  else
    state.suppress_cursor = false
  end

  ensure_float()
  ensure_ctrl_n()
  state.pending = true
  state.response_text = ''
  state.sse_partial = ''
  state.stderr_buffer = ''
  if suppress_first_move then
    vim.defer_fn(function()
      state.suppress_cursor = false
    end, 100)
  end

  start_stream(text)
end

function M.request_line()
  begin_request(vim.api.nvim_get_current_line(), 'No text on the current line.', false)
end

function M.request_selection()
  local text = get_visual_selection()
  local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
  vim.api.nvim_feedkeys(esc, 'n', false)
  begin_request(text, 'No selection to send.', true)
end

function M.cancel()
  reset_state()
end

return M
