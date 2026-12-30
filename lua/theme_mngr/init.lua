---@brief persist colorscheme and sync macOS system appearance

local config = require 'config'

local M = {}

local APPEARANCE_CMD = { 'defaults', 'read', '-g', 'AppleInterfaceStyle' }
local last_system_background = nil
local sync_in_flight = false

local function can_query_macos_appearance()
  return vim.fn.has 'macunix' == 1 and vim.fn.executable 'defaults' == 1
end

local function parse_macos_background(result)
  if result and result.code == 0 and vim.trim(result.stdout or '') == 'Dark' then
    return 'dark'
  end
  return 'light'
end

local function apply_system_background(bg, force)
  if bg == nil then
    return
  end
  local adaptive_out_of_sync = vim.g.colors_name == 'x' and vim.o.background ~= bg
  if not force and bg == last_system_background and not adaptive_out_of_sync then
    return
  end
  last_system_background = bg
  if force or vim.o.background ~= bg then
    vim.o.background = bg
  end
end

function M.sync_background(sync)
  if not can_query_macos_appearance() then
    return
  end

  if sync then
    local ok, obj = pcall(vim.system, APPEARANCE_CMD, { text = true })
    if not ok or not obj then
      return
    end
    local ok_wait, result = pcall(function()
      return obj:wait()
    end)
    if ok_wait then
      apply_system_background(parse_macos_background(result), last_system_background == nil)
    end
    return
  end

  if sync_in_flight then
    return
  end
  sync_in_flight = true

  local ok = pcall(vim.system, APPEARANCE_CMD, { text = true }, function(result)
    local bg = parse_macos_background(result)
    vim.schedule(function()
      sync_in_flight = false
      apply_system_background(bg, false)
    end)
  end)
  if not ok then
    sync_in_flight = false
  end
end

local function colorscheme_exists(name)
  return type(name) == 'string' and vim.tbl_contains(vim.fn.getcompletion('', 'color'), name)
end

local augroup = vim.api.nvim_create_augroup('theme_mngr', { clear = true })

M.sync_background(true)

local theme = config.tbl 'theme' or {}
if vim.g.lite_mode and (theme.colorscheme == nil or theme.colorscheme == 'default') then
  theme.colorscheme = 'github_dark'
end

if colorscheme_exists(theme.colorscheme) then
  vim.cmd.colorscheme(theme.colorscheme)
end

local previous_colorscheme = vim.g.colors_name

vim.api.nvim_create_autocmd('ColorScheme', {
  group = augroup,
  pattern = '*',
  callback = function(event)
    previous_colorscheme = event.match
    if not colorscheme_exists(event.match) then
      return
    end

    if require('core.project_cache').is_active() then
      return
    end

    config.update(function(config_table)
      config_table.theme = config_table.theme or {}
      config_table.theme.colorscheme = event.match
    end)
  end,
  desc = 'Persist selected colorscheme',
})

if can_query_macos_appearance() then
  vim.api.nvim_create_autocmd('ColorSchemePre', {
    group = augroup,
    pattern = 'x',
    callback = function()
      if previous_colorscheme ~= 'x' and last_system_background ~= nil and vim.o.background ~= last_system_background then
        vim.g.colors_name = nil
        vim.o.background = last_system_background
      end
    end,
    desc = 'Sync background to macOS appearance before entering adaptive colorscheme x',
  })

  vim.api.nvim_create_autocmd({ 'FocusGained', 'VimResume' }, {
    group = augroup,
    callback = function()
      M.sync_background(false)
    end,
    desc = 'Sync background with macOS appearance',
  })
end

return M
