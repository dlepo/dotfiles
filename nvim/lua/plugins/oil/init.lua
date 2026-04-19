local M = {
  spec = "https://github.com/stevearc/oil.nvim",
}

function M.setup()
  require("oil").setup({
    default_file_explorer = true,
    view_options = { show_hidden = true },
  })

  vim.keymap.set("n", "<leader>e", "<cmd>Oil<cr>", { desc = "Open Oil file browser" })
  vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory (Oil)" })
end

return M
