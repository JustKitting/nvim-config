-- Define your colors
local colors = {
    background = "#000000",
    search_bg = "#CCCCCC",
    search_fg = "#000000",
    comment_fg = "#a7a7a7",
    normal_fg = "#c6c6c6",
    line_nr_fg = "#c6c6c6",

    keyword_fg = "#c6c6c6",
    function_fg = "#c6c6c6",
    class_fg = "#c6c6c6",
    constant_fg = "#c6c6c6",
    special_fg = "#6c8993",
    operator_fg = "#c6c6c6",
    type_fg = "#c6c6c6",
    preproc_fg = "#c6c6c6",
    number_fg = "#c6c6c6",
    string_fg = "#c6c6c6",
    special_char_fg = "#efefef",
}

vim.api.nvim_set_hl(0, "BlinkCmpGhostText", { fg = "#ffffff" })
vim.api.nvim_set_hl(0, "BlinkCmpGhostText", { bg = "#000000" })

vim.api.nvim_set_hl(0, "Search", { bg = "#36454f", bold = true })
vim.api.nvim_set_hl(0, "CurSearch", { bg = "#000000", fg = "#FFFFFF" })

-- -- Set the colors for the highlight groups
vim.api.nvim_set_hl(0, "IncSearch", { bg = colors.search_bg, fg = colors.search_fg }) -- For incremental search
vim.api.nvim_set_hl(0, "Comment", { fg = colors.comment_fg })

-- -- Set line numbers to the same red as strings
vim.api.nvim_set_hl(0, "LineNr", { fg = colors.line_nr_fg })

vim.api.nvim_set_hl(0, "CursorLineNr", { fg = colors.line_nr_fg })

-- -- Apply the colors to the highlight groups

vim.api.nvim_set_hl(0, "Number", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Keyword", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Function", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Class", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Constant", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Special", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Operator", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Type", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "PreProc", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "SpecialChar", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Identifier", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Statement", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Boolean", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Float", { fg = colors.special_char_fg })
vim.api.nvim_set_hl(0, "Character", { fg = colors.special_char_fg })
--
vim.api.nvim_set_hl(0, "String", { fg = colors.string_fg })

-- Set background color for the current line
vim.api.nvim_set_hl(0, "CursorLine", { bg = '#262626' })

-- Set background color for the current column
vim.api.nvim_set_hl(0, 'CursorColumn', { bg = '#262626' })

-- Ensure the statusline is always shown
vim.opt.laststatus = 2

vim.api.nvim_set_hl(0, 'StatusLine', { fg = '#ffffff', bg = '#3c3c3c' })
-- Set colors for inactive statusline
vim.api.nvim_set_hl(0, 'StatusLineNC', { fg = '#a9a9a9', bg = '#1c1c1c' })

vim.api.nvim_set_hl(0, "Normal", { bg = colors.background })
