return {
	"L3MON4D3/LuaSnip",
	-- follow latest release.
	version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
	-- install jsregexp (optional!).
	build = "make install_jsregexp",
    config = function()
        require("luasnip") -- Explicitly load luasnip
        require("snippets.lua") -- Load your snippets
        require("snippets.js") -- Load your snippets
    end
}
