vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.blood',
  command = 'set filetype=blood',
})
