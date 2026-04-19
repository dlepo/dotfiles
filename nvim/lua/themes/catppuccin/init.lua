local M = {
  spec = "https://github.com/catppuccin/nvim",
}

function M.setup()
  require("catppuccin").setup({
    flavour = "mocha",
  })
end

return M
