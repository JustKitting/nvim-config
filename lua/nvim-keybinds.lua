-- Your existing key mappings and other configurations
local opt = { noremap = true, silent = true }

vim.keymap.set('n', '<leader>ai', function()
  require('ai_assist').request_line()
end, { silent = true, desc = 'Send line to local AI' })

vim.keymap.set('v', '<leader>ai', function()
  require('ai_assist').request_selection()
end, { silent = true, desc = 'Send selection to local AI' })

-- Paste improvements
vim.api.nvim_set_keymap('x', '<leader>yy', '"+y', opt)
vim.api.nvim_set_keymap('v', '<leader>yy', '"+y', opt)
vim.api.nvim_set_keymap('x', '<leader>pp', '"+p', opt)
vim.api.nvim_set_keymap('v', '<leader>pp', '"+p', opt)
vim.api.nvim_set_keymap('n', '<leader>pp', '"+p', opt)
vim.api.nvim_set_keymap("v", "p", '"_dP', opt)

vim.keymap.set('n', '<leader>o', function()
  vim.cmd('Oil')
  vim.defer_fn(function()
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-p>', true, true, true), 'm', false)
  end, 50)
end, opt)

vim.keymap.set('n', '<leader>bx', function()
  vim.cmd('botright 25new')
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
end, { silent = true, desc = 'Open scratch buffer' })

--Terminal mode
vim.api.nvim_set_keymap("v", "p", '"_dP', opt)
--vim.keymap.del('n', 'f') -- Unbinds ';' in normal mode

--commenting
vim.keymap.set('n', '<leader>hh', 'gcc', { remap = true })
vim.keymap.set('v', '<leader>hh', 'gc', { remap = true })

vim.keymap.set('n', '<leader>hr', ':startreplace <CR>', { noremap = true })

-- Open terminal, run npx command, and switch back to the original window
vim.api.nvim_set_keymap('n', '<Leader>we', ":w <CR> :belowright 15sp <CR> :terminal sf project deploy start --source-dir '%' --ignore-conflicts <CR> :wincmd k <CR>", opt)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "java", "javascript","html","css","xml","page","cls" },
  callback = function()
    -- vim.keymap.set('n', '<Leader>ww', ":w <CR>:DeployOrg<CR>", opt)
    vim.api.nvim_set_keymap('n', '<Leader>ww', ":w <CR> :belowright 15sp <CR> :terminal sf project deploy start --source-dir '%' --ignore-conflicts <CR> :wincmd k <CR>", opt)
  end,
})

-- Window navigation
vim.api.nvim_set_keymap('n', '<C-h>', ':wincmd h <CR>', opt)
vim.api.nvim_set_keymap('n', '<C-j>', ':wincmd j <CR>', opt)
vim.api.nvim_set_keymap('n', '<C-k>', ':wincmd k <CR>', opt)
vim.api.nvim_set_keymap('n', '<C-l>', ':wincmd l <CR>', opt)

-- Terminal navigation
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]],{noremap=true})

-- vim.keymap.set('t', '<leader>ww', '<C-\\><C-N>', { noremap = true, silent = true })
-- vim.keymap.set('t', '<leader>wh', '<C-\\><C-N><C-w>h', { noremap = true, silent = true })
-- vim.keymap.set('t', '<leader>wj', '<C-\\><C-N><C-w>j', { noremap = true, silent = true })
-- vim.keymap.set('t', '<leader>wk', '<C-\\><C-N><C-w>k', { noremap = true, silent = true })
-- vim.keymap.set('t', '<leader>wl', '<C-\\><C-N><C-w>l', { noremap = true, silent = true })

-- Buffer Adjustment
vim.keymap.set('n', '<leader>wn', ':Sp<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>wh', ':wincmd h<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>wl', ':wincmd l<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>wj', ':wincmd j<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>wk', ':wincmd k<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>wo', ':wincmd r<CR>:wincmd w<CR>', { noremap = true, silent = true })

vim.keymap.set('n', '<leader>wq', ':q!<CR>', { noremap = true, silent = true })

vim.keymap.set('n', '<leader>tn', ':tabnew <CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>th', ':tabprevious <CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>tl', ':tabnext <CR>', { noremap = true, silent = true })

-- function Force_Toggle()
--   local file_path = vim.fn.expand('%:p') -- Gets the full path of the current file
--   local file_name = vim.fn.expand('%:t') -- Gets the name of the current file
--   local full_command = "force " .. file_path .. " " .. file_name .. "; bash" -- Combine command, path, and name
--   force.cmd = full_command
--   force:toggle()
-- end


-- vim.api.nvim_set_keymap("n", "<leader>fo", "<cmd>lua Force_Toggle()<CR>", { noremap = true, silent = true })
-- vim.api.nvim_set_keymap("n", "<leader>jj", '<cmd>!zellij run --close-on-exit --floating -x 5\\% -y 5\\% --width 90\\% --height 90\\% --cwd %:h -- nu <CR> <CR>', { noremap = true, silent = true })

-- vim.api.nvim_set_keymap('n', "<leader>tt", "<Cmd>ToggleTerm direction=float<CR>", { noremap = true, silent = true })
-- vim.api.nvim_set_keymap('n','*',"<cmd>let @/ = expand(<cword>)<CR>",opt)
-------------------------
---
-- Function to remove trailing whitespace from all lines in the current buffer
-- This will strip trailing spaces/tabs from each line, turning lines with only
-- whitespace into empty lines (preserving the newline/carriage return).
function StripTrailingWhitespace()
    -- Get all lines from the current buffer
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

    -- Iterate over each line and remove trailing whitespace
    for i, line in ipairs(lines) do
        lines[i] = line:gsub("%s+$", "")
    end

    -- Set the modified lines back to the buffer
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end

-- Optional: Map the function to a key, e.g., <leader>ws
vim.api.nvim_set_keymap('n', '<leader>ws', ':lua StripTrailingWhitespace()<CR>', { noremap = true, silent = true })

-- Usage: Call the function with :lua StripTrailingWhitespace()
-- Or use the keymap if set.
