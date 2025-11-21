local map_opt = { noremap = true, silent = true }

local function find_project_root()
  local dir = vim.fn.expand('%:p:h')
  if dir == '' then return nil end
  local root_markers = { '.git', '.svn', '.jj', 'package.json' }  -- Customize markers
  for _, marker in ipairs(root_markers) do
    local root = vim.fn.finddir(marker, dir .. ';')
    if root ~= '' then
      return vim.fn.fnamemodify(root, ':p:h:h')
    end
  end
  return vim.loop.cwd()  -- Fallback to cwd
end

-- local function search_selected_text()
--     local selected_text = ()
--     if selected_text ~= "" then
--         require('telescope.builtin').find_files({ cwd = find_project_root(), hidden = true, default_text = selected_text })
--     else
--         require('telescope.builtin').find_files({ cwd = find_project_root(), hidden = true })
--     end
-- end

_G.search_selected_text = search_selected_text

-- Update your keymap to use the custom function
-- local map_opt = { noremap = true, silent = true }
-- vim.api.nvim_set_keymap("v", "<leader>ff", "<cmd>lua search_selected_text()<CR>", map_opt)
-- vim.api.nvim_set_keymap("n", "<leader>ff", "<cmd>lua require('telescope.builtin').find_files()<CR>", map_opt)

vim.keymap.set('n', '<leader>ff', function()
  require('telescope.builtin').find_files({ cwd = find_project_root()})
end, { desc = 'Find files in project root' })

vim.api.nvim_set_keymap("n", "<leader>fl", "<cmd>Telescope find_files<CR>", map_opt)
vim.api.nvim_set_keymap("n", "<leader>fj", "<cmd>Telescope treesitter<CR>", map_opt)
vim.api.nvim_set_keymap("n", "<leader>fc", ":Telescope commands<CR>",map_opt)
vim.api.nvim_set_keymap("n", "<leader>fb", ":Telescope buffers<CR>",map_opt)


return {
     "nvim-telescope/telescope.nvim",
      tag = "0.1.5", -- Use a stable version or commit
      dependencies = {
        "nvim-lua/plenary.nvim",
        "psiska/telescope-hoogle.nvim"
      },
      config = function()
        require("telescope").setup({
          extensions = {
          },
          on_complete = {
            function()
                local current_file = vim.api.nvim_buf_get_name(0)
                if current_file ~= '' then
                    vim.cmd('cd ' .. vim.fn.fnamemodify(current_file, ':h'))
                end
            end,
          },
        })
        -- require("telescope").load_extension('harpoon')


        local function find_project_root()
          local dir = vim.fn.expand('%:p:h')
          if dir == '' then return nil end
          local root_markers = { '.git', '.svn', '.jj', 'package.json' }  -- Customize markers
          for _, marker in ipairs(root_markers) do
            local root = vim.fn.finddir(marker, dir .. ';')
            if root ~= '' then
              return vim.fn.fnamemodify(root, ':p:h:h')
            end
          end
          return vim.loop.cwd()  -- Fallback to cwd
        end

        local function live_grep_git_dir()
          local git_dir = vim.fn.system(string.format("git -C %s rev-parse --show-toplevel", vim.fn.expand("%:p:h")))
          git_dir = string.gsub(git_dir, "\n", "")
          local cwd = git_dir ~= "" and git_dir or vim.fn.expand("%:p:h")
          local opts = { cwd = find_project_root() }
          require('telescope.builtin').live_grep(opts)
        end

        vim.keymap.set("n", "<leader>fg", live_grep_git_dir, { silent = true })

        local function live_grep_visual()
          local git_dir = vim.fn.system(string.format("git -C %s rev-parse --show-toplevel", vim.fn.expand("%:p:h")))
          git_dir = string.gsub(git_dir, "\n", "")
          local cwd = git_dir ~= "" and git_dir or vim.fn.expand("%:p:h")
          vim.cmd('noau normal! "vy"')
          local selection = vim.fn.getreg('v')
          vim.fn.setreg('v', {})
          local opts = { cwd = cwd , default_text=selection }
          require('telescope.builtin').live_grep(opts)
        end

        vim.keymap.set("v", "<leader>fg", live_grep_visual, { silent = true })
    end,
}
