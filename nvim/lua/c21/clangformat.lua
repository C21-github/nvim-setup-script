vim.api.nvim_create_user_command('ClangFormat', function()
  local file = vim.api.nvim_buf_get_name(0)
  vim.cmd('silent !clang-format -i ' .. vim.fn.shellescape(file) .. ' > /dev/null 2>&1')
  vim.cmd('edit')  -- Reload the file to show changes
end, {})

vim.api.nvim_set_keymap('n', '<leader>cf', ':ClangFormat<CR>', { noremap = true, silent = true, desc = "Clang format"})
