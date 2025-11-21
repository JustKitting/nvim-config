vim.g.mapleader = " "
vim.o.tabstop=4
vim.o.softtabstop=4
vim.o.shiftwidth=4
vim.opt.ignorecase = true
vim.o.expandtab = true
vim.o.smartindent=true
vim.o.wrap=true
vim.o.swapfile=false
vim.o.history=500
vim.o.cursorline=true
vim.o.filetype = "on"
vim.opt.termguicolors = true
vim.opt.showtabline = 0                         -- always show tabs
vim.opt.fdc = "1"
vim.opt.smartindent = true                      -- make indenting smarter again
vim.opt.updatetime = 100                        -- faster completion (4000ms default)
vim.opt.foldclose = "all"
vim.opt.foldopen = "all"
vim.opt.expandtab = true                        -- convert tabs to spaces
vim.opt.ruler = true
vim.opt.numberwidth = 1                         -- set number column width to 2 {default 4}
vim.opt.signcolumn = "auto"                      -- always show the sign column, otherwise it would shift the text each time
vim.opt.winborder = "rounded"
vim.opt.winblend = 10
vim.opt.sidescrolloff = 8
vim.opt.fillchars.eob=""
vim.opt.shortmess:append "c"
vim.opt.whichwrap:append("<,>,[,]")
vim.opt.iskeyword:append("-")
vim.wo.number = true
vim.opt.scrolloff=100
vim.wo.relativenumber = true
vim.opt.mouse = ""
vim.keymap.set("", "<up>", "<nop>", { noremap = true })
vim.keymap.set("", "<down>", "<nop>", { noremap = true })
vim.keymap.set("i", "<up>", "<nop>", { noremap = true })
vim.keymap.set("i", "<down>", "<nop>", { noremap = true })
vim.opt.autochdir = true
vim.opt.virtualedit = "all"
vim.opt.cursorcolumn = true

vim.o.list = true
vim.o.listchars = 'tab:» ,space:⸱,trail:•,eol:↲,nbsp:␣,precedes:«,extends:»'
vim.api.nvim_set_hl(0, 'NonText', { fg = '#2e2e2e' }) -- Lighter gray for non-text characters
vim.api.nvim_set_hl(0, 'SpecialKey', { fg = '#2e2e2e' }) -- Same for special keys
vim.api.nvim_set_hl(0, 'CursorColumn', { bg = '#101010' })
