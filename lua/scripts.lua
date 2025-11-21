vim.api.nvim_exec([[
    au! BufRead,BufNewFile *.component setfiletype html
    au! BufRead,BufNewFile *.cls set filetype=java
    au! BufRead,BufNewFile *.cmp set filetype=html
    au! BufRead,BufNewFile *.trigger set filetype=java
    au! BufRead,BufNewFile *.page set filetype=java
]], false)

vim.api.nvim_exec([[
     function! CornelisLoadWrapper()
      if exists(":CornelisLoad") ==# 2
        CornelisLoad
      endif
    endfunction

    au BufReadPre *.agda call CornelisLoadWrapper()
    au BufReadPre *.lagda* call CornelisLoadWrapper()

    au BufRead,BufNewFile *.agda call AgdaFiletype()
    au QuitPre *.agda :CornelisCloseInfoWindows
    function! AgdaFiletype()
        nnoremap <buffer> <leader>l :CornelisLoad<CR>
        nnoremap <buffer> <leader>r :CornelisRefine<CR>
        nnoremap <buffer> <leader>d :CornelisMakeCase<CR>
        nnoremap <buffer> <leader>, :CornelisTypeContext<CR>
        nnoremap <buffer> <leader>. :CornelisTypeContextInfer<CR>
        nnoremap <buffer> <leader>n :CornelisSolve<CR>
        nnoremap <buffer> <leader>a :CornelisAuto<CR>
        nnoremap <buffer> gd        :CornelisGoToDefinition<CR>
        nnoremap <buffer> [/        :CornelisPrevGoal<CR>
        nnoremap <buffer> ]/        :CornelisNextGoal<CR>
        nnoremap <buffer> <C-A>     :CornelisInc<CR>
        nnoremap <buffer> <C-X>     :CornelisDec<CR>
    endfunction
]], false)
