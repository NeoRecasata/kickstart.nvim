-- Follows Dev's theme in Neovim.
--
-- Dev (the workspace app) writes its active theme to
-- ~/Library/Application Support/Dev/theme.json (DEV_THEME_FILE overrides the
-- path, for tests). Inside Dev (DEV_TERMINAL_ID is set) this reads the file,
-- picks the mode from 'background' (Neovim sets it from the terminal, which Dev
-- tells when its Appearance changes), loads the theme's own colorscheme when its
-- plugin is installed and the `dev` colorscheme otherwise, then puts the
-- theme's background on the groups that draw the editor's edges so Neovim
-- matches the terminal. Outside Dev the file is ignored and `dev` loads.
--
-- theme.json: { name, darkOnly, mode, nvim = { dark, light },
--   dark = { background, foreground, cursor, selectionBackground, palette[16] },
--   light = { same } }  (`light` is missing for a dark-only theme).
-- The names in `nvim` are colorscheme names; `dev` means no plugin. The names
-- below with a loader need setup first; the others load with :colorscheme and
-- follow 'background' themselves (gruvbox, everforest, solarized, oxocarbon,
-- and nord, which has no light variant).

local M = {}

local in_dev = vim.env.DEV_TERMINAL_ID ~= nil and vim.env.DEV_TERMINAL_ID ~= ''
local file = vim.env.DEV_THEME_FILE or vim.fs.joinpath(vim.env.HOME, 'Library', 'Application Support', 'Dev', 'theme.json')

local loaders = {
  ['onedark-dark'] = function()
    require('onedark').setup { style = 'dark' }
    require('onedark').load()
  end,
  ['onedark-light'] = function()
    require('onedark').setup { style = 'light' }
    require('onedark').load()
  end,
  ['github_dark'] = function()
    require('github-theme').setup {}
    vim.cmd.colorscheme 'github_dark'
  end,
  ['github_light'] = function()
    require('github-theme').setup {}
    vim.cmd.colorscheme 'github_light'
  end,
}

--- The parsed theme.json, or nil outside Dev, when missing or malformed.
function M.read()
  if not in_dev then return nil end
  local f = io.open(file, 'r')
  if not f then return nil end
  local text = f:read '*a'
  f:close()
  local ok, data = pcall(vim.json.decode, text)
  if not ok or type(data) ~= 'table' then return nil end
  return data
end

--- The theme's colors for a mode, or the dark ones when the theme has no such mode.
local function colors_for(data, mode)
  if not data then return nil end
  local c = data[mode] or data.dark
  if type(c) ~= 'table' or type(c.background) ~= 'string' then return nil end
  return c
end

--- Colors in the shape colors/dev.lua reads from ghostty.conf, or nil.
function M.palette(dark)
  local c = colors_for(M.read(), dark and 'dark' or 'light')
  if not c or type(c.palette) ~= 'table' or #c.palette < 16 then return nil end
  local out = { background = c.background, foreground = c.foreground, ['selection-background'] = c.selectionBackground, palette = {} }
  for i = 0, 15 do
    out.palette[i] = c.palette[i + 1]
  end
  if not (out.foreground and out['selection-background']) then return nil end
  return out
end

local edge_groups = {
  'Normal',
  'NormalNC',
  'SignColumn',
  'LineNr',
  'CursorLineNr',
  'FoldColumn',
  'EndOfBuffer',
  'WinSeparator',
  'VertSplit',
  'NvimTreeNormal',
  'NvimTreeNormalNC',
  'NvimTreeEndOfBuffer',
  'NvimTreeWinSeparator',
}

--- Put the theme's background on the edge groups, keeping each group's foreground.
local function force_background()
  local data = M.read()
  local c = colors_for(data, vim.o.background)
  if not c then return end
  for _, name in ipairs(edge_groups) do
    local cur = vim.api.nvim_get_hl(0, { name = name, link = false })
    cur.bg = c.background
    cur.ctermbg = nil
    if name:find 'EndOfBuffer' then cur.fg = c.background end
    vim.api.nvim_set_hl(0, name, cur)
  end
end

local busy = false

--- Load the colorscheme theme.json names for the current mode, or `dev`.
function M.apply()
  if busy then return end
  busy = true
  local data = M.read()
  local name = data and type(data.nvim) == 'table' and data.nvim[vim.o.background] or 'dev'
  local loaded = false
  if name ~= 'dev' then
    local loader = loaders[name]
    loaded = pcall(loader or function() vim.cmd.colorscheme(name) end)
  end
  if not loaded then pcall(vim.cmd.colorscheme, 'dev') end
  force_background()
  busy = false
end

local watcher, timer

local function reload_soon()
  if not timer then return end
  timer:stop()
  timer:start(150, 0, vim.schedule_wrap(M.apply))
end

function M.setup()
  vim.cmd.colorscheme 'dev'
  if not in_dev then return end

  local group = vim.api.nvim_create_augroup('DevTheme', { clear = true })
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = group,
    callback = function()
      if not busy then force_background() end
    end,
  })
  vim.api.nvim_create_autocmd('OptionSet', { group = group, pattern = 'background', callback = reload_soon })
  vim.api.nvim_create_autocmd('VimLeavePre', {
    group = group,
    callback = function()
      for _, h in ipairs { timer, watcher } do
        if h and not h:is_closing() then
          h:stop()
          h:close()
        end
      end
      timer, watcher = nil, nil
    end,
  })

  -- Watch the folder: Dev replaces the file, so a watch on the file goes stale.
  local dir, base = vim.fs.dirname(file), vim.fs.basename(file)
  timer = vim.uv.new_timer()
  watcher = vim.uv.new_fs_event()
  if watcher and vim.uv.fs_stat(dir) then
    watcher:start(dir, {}, function(err, filename)
      if not err and filename == base then reload_soon() end
    end)
  end
  M.apply()
end

return M
