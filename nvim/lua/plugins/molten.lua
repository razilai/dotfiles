return {
  {
    "benlubas/molten-nvim",
    version = "^1.0.0", -- use version <2.0.0 to avoid breaking changes
    build = ":UpdateRemotePlugins",
    ft = { "python", "r", "julia", "bash", "lua" },
    dependencies = { "3rd/image.nvim" },
    init = function()
      -- these must be set before the plugin loads
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_output_win_border = "rounded"
      vim.g.molten_virt_text_output = true
      vim.g.molten_auto_open_output = false
    end,
    keys = {
      { "<leader>mi", ":MoltenInit<CR>", desc = "Molten Init" },
      { "<leader>ml", ":MoltenEvaluateLine<CR>", desc = "Molten Eval Line" },
      { "<leader>mv", ":<C-u>MoltenEvaluateVisual<CR>", mode = "v", desc = "Molten Eval Visual" },
      { "<leader>md", ":MoltenDelete<CR>", desc = "Molten Delete Cell Output" },
    },
  },
  {
    "3rd/image.nvim",
    opts = {
      backend = "kitty",
      max_width = 100,
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
      window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
    },
  },
}