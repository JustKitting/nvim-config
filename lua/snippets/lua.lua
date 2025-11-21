-- luasnip.lua
local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local extras = require("luasnip.extras")
local fmt = require("luasnip.extras.fmt").fmt
local rep = extras.rep

local function get_clipboard()
    local content = vim.fn.getreg('"')
    if type(content) == "string" and content ~= "" then
        return content
    else
        print("Nothing on the register")
        return ""
    end
end

-- ls.add_snippets("lua", { })
