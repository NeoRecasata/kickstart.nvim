-- Dev: matches the terminal colors of Dev, Neo's workspace app.
--
-- Inside Dev, ~/Library/Application Support/Dev/theme.json comes first (see
-- lua/custom/dev_theme.lua). Dev writes its terminal palette for each mode (from its Rim tokens) to
-- ~/Library/Application Support/Dev/ghostty.conf and ghostty-light.conf.
-- This reads the file for the current 'background' so Neovim's colors follow
-- Dev's exactly; the copies below are used when the files are missing.
-- The background is Dev's own, so Dev's window padding blends into Neovim.

local fallback = {
  dark = {
    background = '#030201',
    foreground = '#efebe4',
    ['selection-background'] = '#133555',
    palette = {
      [0] = '#191511',
      '#e66f64',
      '#69c27e',
      '#e4b750',
      '#61a3e6',
      '#e76498',
      '#39bab4',
      '#cecac3',
      '#504c47',
      '#ff887c',
      '#83dc97',
      '#fcd176',
      '#83c0ff',
      '#ff89b4',
      '#6ad6cf',
      '#f5f1ec',
    },
  },
  light = {
    background = '#f8f6f4',
    foreground = '#1e1a14',
    ['selection-background'] = '#bcd8f5',
    palette = {
      [0] = '#312d28',
      '#c9302d',
      '#0a7e3a',
      '#a67700',
      '#0465af',
      '#b62268',
      '#00847e',
      '#d4d0cb',
      '#75716b',
      '#e24942',
      '#319751',
      '#c09000',
      '#2b7ec9',
      '#cf4680',
      '#209993',
      '#f1eeea',
    },
  },
}

local function read_dev_colors(dark)
  -- Inside Dev, theme.json (the active theme) comes first.
  local ok, theme = pcall(function() return require('custom.dev_theme').palette(dark) end)
  if ok and theme then return theme end
  local colors = vim.deepcopy(fallback[dark and 'dark' or 'light'])
  local file = vim.fs.joinpath(vim.env.HOME, 'Library', 'Application Support', 'Dev', dark and 'ghostty.conf' or 'ghostty-light.conf')
  if vim.uv.fs_stat(file) == nil then return colors end
  for line in io.lines(file) do
    local index, hex = line:match '^palette%s*=%s*(%d+)=(#%x%x%x%x%x%x)'
    if index then
      colors.palette[tonumber(index)] = hex
    else
      local key, value = line:match '^([%w-]+)%s*=%s*(#%x%x%x%x%x%x)'
      if key then colors[key] = value end
    end
  end
  return colors
end

-- Mix two #rrggbb colors; t = 0 gives a, t = 1 gives b.
local function mix(a, b, t)
  local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
  local out = '#'
  for i = 2, 6, 2 do
    out = out .. string.format('%02x', math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * t + 0.5))
  end
  return out
end

vim.o.termguicolors = true

local dark = vim.o.background == 'dark'
local c = read_dev_colors(dark)
local bg, fg, p = c.background, c.foreground, c.palette

require('mini.base16').setup {
  palette = {
    base00 = bg, -- background
    base01 = mix(bg, fg, dark and 0.07 or 0.05), -- cursor line, floats, menus
    base02 = c['selection-background'], -- selection, status line
    base03 = mix(bg, fg, 0.45), -- comments, line numbers
    base04 = mix(bg, fg, 0.70), -- dim foreground
    base05 = fg, -- foreground
    base06 = mix(fg, p[15], 0.5),
    base07 = p[15],
    base08 = p[1], -- red: variables, errors
    base09 = mix(p[1], p[3], 0.5), -- orange: numbers, constants
    base0A = p[3], -- yellow: types
    base0B = p[2], -- green: strings
    base0C = p[6], -- cyan: escapes, regex
    base0D = p[4], -- blue: functions
    base0E = p[5], -- magenta: keywords
    base0F = p[9], -- bright red: deprecated, embedded
  },
  use_cterm = false,
}

vim.g.colors_name = 'dev'

-- Keep the gutter and window edges on the plain background, so nothing draws
-- a strip against Dev's padding.
local hl = function(name, val) vim.api.nvim_set_hl(0, name, val) end
local lnr = mix(bg, fg, 0.35)
hl('LineNr', { fg = lnr, bg = bg })
hl('CursorLineNr', { fg = fg, bg = bg, bold = true })
hl('SignColumn', { bg = bg })
hl('FoldColumn', { fg = lnr, bg = bg })
hl('WinSeparator', { fg = p[5], bg = bg, bold = true })
hl('EndOfBuffer', { fg = bg, bg = bg })

-- A quiet status line (lualine's 'auto' theme builds on it)
local bar = mix(bg, fg, dark and 0.09 or 0.07)
hl('StatusLine', { fg = mix(bg, fg, 0.8), bg = bar })
hl('StatusLineNC', { fg = mix(bg, fg, 0.5), bg = bar })
for _, group in ipairs {
  'GitSignsAdd',
  'GitSignsChange',
  'GitSignsDelete',
  'DiagnosticSignError',
  'DiagnosticSignWarn',
  'DiagnosticSignInfo',
  'DiagnosticSignHint',
} do
  local cur = vim.api.nvim_get_hl(0, { name = group, link = false })
  cur.bg = nil
  hl(group, cur)
end

-- Reload when 'background' changes (the terminal reports light or dark).
-- Only while this scheme is the active one; the group is cleared on re-source.
local group = vim.api.nvim_create_augroup('DevColorscheme', { clear = true })
vim.api.nvim_create_autocmd('OptionSet', {
  group = group,
  pattern = 'background',
  callback = function()
    if vim.g.colors_name == 'dev' then vim.schedule(function() vim.cmd.colorscheme 'dev' end) end
  end,
})
