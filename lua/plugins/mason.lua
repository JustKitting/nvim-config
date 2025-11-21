return {
    "williamboman/mason.nvim",
    config = function()
        require("mason").setup({
            handlers = {
                function(server_name)
                  require("lspconfig")[server_name].setup({})
                end,
            },
        })
    end
}
