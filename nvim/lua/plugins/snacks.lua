return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      -- Enabled modules
      bigfile = { enabled = true },
      explorer = { enabled = true },
      input = { enabled = true },
      lazygit = { enabled = true },
      picker = { enabled = true },
      quickfile = { enabled = true },

      -- Explicitly disabled modules
      bufdelete = { enabled = false },
      dashboard = { enabled = false },
      indent = { enabled = false },
      notifier = { enabled = false },
      scroll = { enabled = false },
      statuscolumn = { enabled = false },
      words = { enabled = false },
    },
    keys = {
      -- Files & Buffers
      { "<leader><space>", function() Snacks.picker.files() end, desc = "Find files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>e", function() Snacks.explorer() end, desc = "Toggle file explorer" },

      -- Search & Diagnostics
      { "<leader>sg", function() Snacks.picker.grep() end, desc = "Live grep" },
      { "<leader>/", function() Snacks.picker.grep() end, desc = "Live grep" },
      { "<leader>sw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep word / selection" },
      { "<leader>sh", function() Snacks.picker.help() end, desc = "Help pages" },
      { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Workspace diagnostics" },
      { "<leader>xx", function() Snacks.picker.diagnostics() end, desc = "Workspace diagnostics" },
      { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
      { "<leader>xX", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
      { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "Document LSP symbols" },
      { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Workspace LSP symbols" },

      -- Git
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
      { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Git diff hunks" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log" },
    },
  },
}
