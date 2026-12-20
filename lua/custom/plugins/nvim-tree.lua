-- File explorer
-- https://github.com/nvim-tree/nvim-tree.lua

vim.pack.add { { src = 'https://github.com/nvim-tree/nvim-tree.lua', version = vim.version.range '*' } }
require('nvim-tree').setup {}

vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<CR>', { desc = 'File [E]xplorer' })

-- Auto-open nvim-tree when opening a directory or an empty buffer
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function(data)
    local is_directory = vim.fn.isdirectory(data.file) == 1
    local no_name = data.file == '' and vim.bo[data.buf].buftype == ''
    if is_directory then
      vim.cmd.cd(data.file)
      require('nvim-tree.api').tree.open()
    elseif no_name then
      require('nvim-tree.api').tree.open()
    end
  end,
})
