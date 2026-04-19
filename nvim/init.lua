-- Leader keys
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core editor behavior
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.clipboard = "unnamedplus"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"

-- Keep built-in netrw minimal when it is opened directly.
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3

-- This setup relies on Neovim's built-in package manager (0.12+).
if vim.fn.has("nvim-0.12") == 0 then
  vim.notify("This config uses Neovim 0.12+ (vim.pack).", vim.log.levels.WARN)
  return
end

-- Load plugin specs and plugin-local configuration.
require("plugins").setup()

-- Theme cycle is kept separate from plugin definitions.
require("config.theme_cycle").setup()
