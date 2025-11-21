return {
    cmd = {
      'java',
      '-jar',
      vim.fn.expand('~/.local/share/nvim/mason/share/apex-language-server/apex-jorje-lsp.jar'),
      '--stdio',
    },
    filetypes = { "apex" , "cls" }, -- Ensure LSP starts for Apex files
    settings = {
      apex_jar_path = vim.fn.expand('~/.local/share/nvim/mason/share/apex-language-server/apex-jorje-lsp.jar'),
      apex_enable_semantic_errors = true,
      apex_enable_completion_statistics = false,
    },
    root_dir = vim.fs.dirname(vim.fs.find({ "sfdx-project.json", ".git" }, { upward = true })[1]),
}
