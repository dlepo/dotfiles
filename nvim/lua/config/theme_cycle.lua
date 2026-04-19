local M = {}

local themes = {
  "catppuccin-mocha",
  "tokyonight-night",
  "kanagawa-wave",
  "gruvbox",
  "rose-pine",
  "carbonfox",
}

local theme_idx = 1

local function apply_theme(name)
  vim.cmd.colorscheme(name)
end

local function cycle_theme()
  theme_idx = (theme_idx % #themes) + 1
  apply_theme(themes[theme_idx])
  vim.notify("Theme: " .. themes[theme_idx])
end

function M.setup()
  vim.keymap.set("n", "<leader>ut", cycle_theme, { desc = "Toggle theme" })
  apply_theme(themes[theme_idx])
end

return M
