-- Start screen
-- https://github.com/nvimdev/dashboard-nvim

vim.pack.add { 'https://github.com/nvimdev/dashboard-nvim' }
require('dashboard').setup {
  theme = 'doom',
  config = {
    header = {
      '',
      ' ███╗   ██╗███████╗ ██████╗ ',
      ' ████╗  ██║██╔════╝██╔═══██╗',
      ' ██╔██╗ ██║█████╗  ██║   ██║',
      ' ██║╚██╗██║██╔══╝  ██║   ██║',
      ' ██║ ╚████║███████╗╚██████╔╝',
      ' ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ',
      '',
      '',
    },
    center = {
      { icon = '  ', desc = 'Find File        ', key = 'f', action = 'Telescope find_files' },
      { icon = '  ', desc = 'Recent Files     ', key = 'r', action = 'Telescope oldfiles' },
      { icon = '  ', desc = 'Find Word        ', key = 'g', action = 'Telescope live_grep' },
      { icon = '  ', desc = 'File Tree        ', key = 'e', action = 'NvimTreeToggle' },
      { icon = '  ', desc = 'Quit             ', key = 'q', action = 'qa' },
    },
  },
}
