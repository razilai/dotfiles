return {
  "linux-cultist/venv-selector.nvim",
  cmd = "VenvSelect",
  opts = {
    options = {
      notify_user_on_venv_activation = true,
    },
    -- This 'search' table tells the plugin exactly where to look
    search = {
      anaconda_base = {
        -- conda base is detected in lua/config/options.lua (vim.g.conda_base)
        command = "fd python$ " .. (vim.g.conda_base or "~/miniconda3") .. "/bin --full-path --color never -E /proc",
      },
      -- You can keep the default searches if you want, or they might be auto-merged
    },
  },
  ft = "python",
  keys = { { "<leader>cv", "<cmd>:VenvSelect<cr>", desc = "Select VirtualEnv", ft = "python" } },
}
