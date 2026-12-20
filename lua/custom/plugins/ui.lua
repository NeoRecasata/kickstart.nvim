-- Look and feel: notifications, cmdline, statusline, tabs, scrolling, colors

local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  gh 'MunifTanjim/nui.nvim',
  gh 'rcarriga/nvim-notify',
  gh 'folke/noice.nvim',
  gh 'nvim-lualine/lualine.nvim',
  { src = gh 'akinsho/bufferline.nvim', version = vim.version.range '*' },
  gh 'karb94/neoscroll.nvim',
  gh 'catgoose/nvim-colorizer.lua',
  gh 'HiPhish/rainbow-delimiters.nvim',
}

-- Animated notification popups
require('notify').setup {
  stages = 'fade_in_slide_out',
  timeout = 3000,
  max_height = function() return math.floor(vim.o.lines * 0.75) end,
  max_width = function() return math.floor(vim.o.columns * 0.75) end,
}

-- Floating cmdline, messages, and popups
require('noice').setup {
  lsp = {
    override = {
      ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
      ['vim.lsp.util.stylize_markdown'] = true,
      ['cmp.entry.get_documentation'] = true,
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true,
  },
}

-- Statusline (replaces mini.statusline)
require('lualine').setup {
  options = {
    theme = 'auto',
    section_separators = { left = '', right = '' },
    component_separators = { left = '', right = '' },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', 'diagnostics' },
    lualine_c = { { 'filename', path = 1 } },
    lualine_x = { 'filetype' },
    lualine_y = { 'progress' },
    lualine_z = { 'location' },
  },
}

-- Tab bar for open buffers
require('bufferline').setup {
  options = {
    diagnostics = 'nvim_lsp',
    offsets = {
      { filetype = 'NvimTree', text = 'File Explorer', highlight = 'Directory', separator = true },
    },
  },
}
vim.keymap.set('n', '<S-h>', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Prev buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>BufferLineCycleNext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bp', '<cmd>BufferLineTogglePin<CR>', { desc = '[B]uffer [P]in' })
vim.keymap.set('n', '<leader>bx', '<cmd>BufferLineCloseOthers<CR>', { desc = '[B]uffer Close Others' })

-- Smooth scrolling (page-level)
require('neoscroll').setup {
  mappings = { '<C-u>', '<C-d>', '<C-b>', '<C-f>', 'zt', 'zz', 'zb' },
}

-- Inline color previews for hex, rgb, etc.
require('colorizer').setup {
  filetypes = { '*' },
  options = { parsers = { css = true, css_fn = true } },
}

-- Rainbow delimiters work without setup
