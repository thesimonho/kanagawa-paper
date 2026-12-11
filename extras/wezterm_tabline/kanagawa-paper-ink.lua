-----------------------------------------------------------------------------
--- Kanagawa Paper Ink
--- Upstream: https://github.com/thesimonho/kanagawa-paper/tree/main/extras/wezterm_tabline/kanagawa-paper-ink.lua
--- URL: https://github.com/michaelbrusegard/tabline.wez
-----------------------------------------------------------------------------

local M = {}

M = {
  normal_mode = {
    a = { fg = "#363646", bg = "#c4b28a" },
    b = { fg = "#c4b28a", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  copy_mode = {
    a = { fg = "#363646", bg = "#c4746e" },
    b = { fg = "#c4746e", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  search_mode = {
    a = { fg = "#363646", bg = "#938AA9" },
    b = { fg = "#938AA9", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  window_mode = {
    a = { fg = "#363646", bg = "#c4b28a" },
    b = { fg = "#c4b28a", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  resize_mode = {
    a = { fg = "#363646", bg = "#605674" },
    b = { fg = "#605674", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  tab_mode = {
    a = { fg = "#363646", bg = "#6A9589" },
    b = { fg = "#6A9589", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  default_mode = {
    a = { fg = "#363646", bg = "#c4746e" },
    b = { fg = "#c4746e", bg = "#363646" },
    c = { fg = "#9e9b93", bg = "#16161D" },
  },
  tab = {
    active = { fg = '#c4b28a', bg = '#1F1F28', bold = true },
    inactive = { fg = '#9e9b93', bg = '#16161D' },
    inactive_hover = { fg = '#a292a3', bg = '#1F1F28' },
  },
  ansi = {
    "#393836",
    "#c4746e",
    "#699469",
    "#c4b28a",
    "#435965",
    "#a292a3",
    "#8ea49e",
    "#C8C093",
  },
  brights = {
    "#aca9a4",
    "#cc928e",
    "#72a072",
    "#d4c196",
    "#698a9b",
    "#b4a7b5",
    "#96ada7",
    "#d5cd9d",
  },
}

return M
