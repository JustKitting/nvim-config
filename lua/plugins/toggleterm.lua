return {
 "akinsho/toggleterm.nvim",
 config = function()
   -- Setup toggleterm with your desired global settings
   require("toggleterm").setup({
     direction = "float", -- Default direction for all terminals
     start_in_insert = true, -- Optional: start terminal in insert mode
     on_open = function(term)
       vim.api.nvim_buf_call(term.bufnr, function()
         vim.fn.jobstart("nu", { cwd = term.dir })
       end)
     end,
   })

   -- Create a custom terminal with a specific command
   local Terminal = require("toggleterm.terminal").Terminal
   local custom_terminal = Terminal:new({
     cmd = "nu", -- Replace with your command, e.g., "python main.py"
     direction = "float", -- Matches your keybinding's direction
     close_on_exit= true, -- Optional: close terminal when command exits
     start_in_insert = true, -- Optional: start terminal in insert mode
     dir = vim.fn.expand("%:p:h"), -- Run in the current file's directory
   })

   -- Function to toggle the custom terminal
   function _G.toggle_custom_terminal()
     custom_terminal:toggle()
   end
 end,
}
