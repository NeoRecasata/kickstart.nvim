-- Flutter and Dart tooling
-- https://github.com/nvim-flutter/flutter-tools.nvim

vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/stevearc/dressing.nvim', -- optional, for vim.ui.select
  'https://github.com/nvim-flutter/flutter-tools.nvim',
}
require('flutter-tools').setup {}

vim.keymap.set('n', '<leader>F', '<cmd>Telescope flutter commands<CR>', { desc = '[F]lutter Commands', silent = true })
