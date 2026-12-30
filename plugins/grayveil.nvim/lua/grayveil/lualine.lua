---@file lua/grayveil/lualine.lua
---@brief Lualine theme definitions for grayveil.nvim.
---@author Oswin
---@email ouzw.mail@gmail.com
---@license Apache-2.0

local M = {}

function M.get(theme)
  local grayveil = require("grayveil")
  local selected_theme = grayveil.resolve(theme)
  local transparent = grayveil.options.transparent == true

  if selected_theme.background == "light" then
    local c = { bg = transparent and "NONE" or "#f5f1ec", fg = "#544d46" }
    local b = { bg = "#ece7e1", fg = "#3a3530" }
    local command = { a = { bg = "#f0e7d4", fg = "#855508", gui = "bold" }, b = b, c = c }
    local inactive_hl = { bg = transparent and "NONE" or "#f5f1ec", fg = "#736b63" }

    return {
      normal = { a = { bg = "#e7dbd0", fg = "#9e3e1a", gui = "bold" }, b = b, c = c },
      insert = { a = { bg = "#e4ece4", fg = "#2f5e3d", gui = "bold" }, b = b, c = c },
      visual = { a = { bg = "#ece4ef", fg = "#693d7a", gui = "bold" }, b = b, c = c },
      replace = { a = { bg = "#f2e2e3", fg = "#a8333c", gui = "bold" }, b = b, c = c },
      command = command,
      terminal = command,
      inactive = { a = inactive_hl, b = inactive_hl, c = inactive_hl },
    }
  end

  local c = { bg = transparent and "NONE" or "#0a0807", fg = "#b6aaa2" }
  local b = { bg = "#15110f", fg = "#d8d0c8" }
  local command = { a = { bg = "#241e11", fg = "#c8aa5e", gui = "bold" }, b = b, c = c }
  local inactive_hl = { bg = transparent and "NONE" or "#0a0807", fg = "#8f8580" }

  return {
    normal = { a = { bg = "#251914", fg = "#d9865f", gui = "bold" }, b = b, c = c },
    insert = { a = { bg = "#102215", fg = "#7fbf7a", gui = "bold" }, b = b, c = c },
    visual = { a = { bg = "#221728", fg = "#b77adf", gui = "bold" }, b = b, c = c },
    replace = { a = { bg = "#2a1212", fg = "#d8736a", gui = "bold" }, b = b, c = c },
    command = command,
    terminal = command,
    inactive = { a = inactive_hl, b = inactive_hl, c = inactive_hl },
  }
end

return M
