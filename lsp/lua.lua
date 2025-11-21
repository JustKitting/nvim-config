return {
    cmd = {
        'lua-language-server'
    },
    filetypes = { "lua" }, -- Ensure LSP starts for Apex files
    settings = {},
    room_markers = { ".git" },
    -- root_dir = vim.fs.dirname(vim.fs.find({ ".git" }, { upward = true })[1]),
}
