-- Git, terminal, diagnostics list and HTML tag editing

local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  gh 'nvim-lua/plenary.nvim',
  gh 'kdheepak/lazygit.nvim',
  { src = gh 'akinsho/toggleterm.nvim', version = vim.version.range '*' },
  gh 'folke/trouble.nvim',
  gh 'windwp/nvim-ts-autotag',
}

-- Lazygit integration
vim.keymap.set('n', '<leader>gg', '<cmd>LazyGit<CR>', { desc = 'Lazy[G]it' })

-- Floating terminal (<C-\> toggles it)
require('toggleterm').setup {
  open_mapping = [[<C-\>]],
  direction = 'float',
  float_opts = {
    border = 'curved',
  },
}
vim.keymap.set('n', '<leader>tf', '<cmd>ToggleTerm direction=float<CR>', { desc = '[T]erminal [F]loat' })
vim.keymap.set('n', '<leader>tv', '<cmd>ToggleTerm direction=vertical size=80<CR>', { desc = '[T]erminal [V]ertical' })
vim.keymap.set('n', '<leader>th', '<cmd>ToggleTerm direction=horizontal size=15<CR>', { desc = '[T]erminal [H]orizontal' })

-- Pretty diagnostics list
require('trouble').setup {}
vim.keymap.set('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', { desc = 'Diagnostics (Trouble)' })
vim.keymap.set('n', '<leader>xb', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', { desc = 'Buffer Diagnostics (Trouble)' })
vim.keymap.set('n', '<leader>xs', '<cmd>Trouble symbols toggle<CR>', { desc = 'Symbols (Trouble)' })

-- Auto close/rename HTML tags
require('nvim-ts-autotag').setup {}
