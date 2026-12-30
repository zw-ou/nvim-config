---@file lua/grayveil/palette.lua
---@brief Color palette for grayveil.nvim.
---@author Oswin
---@email ouzw.mail@gmail.com
---@license Apache-2.0

local M = {}

local theme_names = {
  "grayveil",
  "emberveil",
}

M.themes = {
  grayveil = {
    name = "grayveil",
    background = "light",
    colors = {
      bg = "#fbf9f6",
      bg_alt = "#f3efe9",
      bg_float = "#f5f1ec",
      bg_sidebar = "#f3efe9",
      bg_panel = "#f3efe9",
      bg_panel_line = "#e7e0d8",
      bg_hover = "#ebe4dc",
      bg_status = "#ece7e1",
      fg = "#2c2723",
      fg_soft = "#544d46",
      fg_muted = "#736b63",
      fg_faint = "#9e968d",
      border = "#be5228",
      border_muted = "#d4cdc6",
      selection = "#e6ddd3",
      visual = "#e9dcd0",
      cursor = "#be5228",
      cursor_fg = "#fbf9f6",
      line = "#f2ede6",
      red = "#b83b44",
      orange = "#b84f26",
      yellow = "#94610a",
      green = "#3c6e4b",
      cyan = "#2b6b73",
      blue = "#355c87",
      purple = "#754987",
      pink = "#9e4458",
      accent = "#be5228",
      builtin = "#544d46",
      constant = "#be5228",
      function_builtin = "#355c87",
      property = "#544d46",
      diff_add_bg = "#e3ede2",
      diff_change_bg = "#e4ebf2",
      diff_delete_bg = "#f3e2e3",
      diff_text_bg = "#d4e0ec",
      search_fg = "#2c2723",
      search_bg = "#eedcb2",
      inc_search_bg = "#e5a97c",
      substitute_fg = "#fbf9f6",
      substitute_bg = "#be5228",
      dropbar_current_context = "#ece7e1",
      dropbar_hover = "#e5ded6",
      none = "NONE",
    },
  },
  emberveil = {
    name = "emberveil",
    background = "dark",
    colors = {
      bg = "#050505",
      bg_alt = "#0d0c0b",
      bg_float = "#15110f",
      bg_sidebar = "#0a0908",
      bg_panel = "#070707",
      bg_panel_line = "#1c130f",
      bg_hover = "#19120f",
      bg_status = "#0a0807",
      fg = "#d8d0c8",
      fg_soft = "#b6aaa2",
      fg_muted = "#8f8580",
      fg_faint = "#6d6460",
      border = "#d9865f",
      border_muted = "#7a4a34",
      selection = "#2a211d",
      visual = "#34241d",
      cursor = "#d9865f",
      cursor_fg = "#050505",
      line = "#14100e",
      red = "#d8736a",
      orange = "#d9865f",
      yellow = "#c8aa5e",
      green = "#7fbf7a",
      cyan = "#6db6c2",
      blue = "#7fa6d9",
      purple = "#b77adf",
      pink = "#d789b7",
      accent = "#d9865f",
      builtin = "#b6aaa2",
      constant = "#d9865f",
      function_builtin = "#7fa6d9",
      property = "#b6aaa2",
      diff_add_bg = "#102215",
      diff_change_bg = "#111d2c",
      diff_delete_bg = "#2a1212",
      diff_text_bg = "#233047",
      search_fg = "#050505",
      search_bg = "#c8aa5e",
      inc_search_bg = "#d9865f",
      substitute_fg = "#f3e6d8",
      substitute_bg = "#513226",
      dropbar_current_context = "#1a120e",
      dropbar_hover = "#251914",
      none = "NONE",
    },
  },
}

M.colors = M.themes.grayveil.colors

function M.get(name)
  name = name or "grayveil"
  local theme = M.themes[name]
  if theme == nil then
    error(("grayveil.nvim: unknown theme '%s'"):format(tostring(name)), 2)
  end

  return theme
end

function M.names()
  local names = {}
  for index, name in ipairs(theme_names) do
    names[index] = name
  end
  return names
end

return M
