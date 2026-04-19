local M = {}

local plugin_modules = {
  "oil",
}

local theme_modules = {
  "catppuccin",
  "tokyonight",
  "kanagawa",
  "gruvbox",
  "rose_pine",
  "nightfox",
}

function M.setup()
  local loaded_plugins = {}
  local specs = {}

  for _, module_name in ipairs(plugin_modules) do
    local plugin = require("plugins." .. module_name)
    table.insert(loaded_plugins, plugin)
    table.insert(specs, plugin.spec)
  end

  for _, module_name in ipairs(theme_modules) do
    local theme = require("themes." .. module_name)
    table.insert(loaded_plugins, theme)
    table.insert(specs, theme.spec)
  end

  vim.pack.add(specs)

  for _, plugin in ipairs(loaded_plugins) do
    if type(plugin.setup) == "function" then
      plugin.setup()
    end
  end
end

return M
