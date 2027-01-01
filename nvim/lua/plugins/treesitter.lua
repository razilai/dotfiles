local default_parsers = {
  "bash",
  "csv",
  "diff",
  "gitcommit",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "sql",
  "toml",
  "typst",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    cmd = {
      "TSInstall",
      "TSUpdate",
      "TSUninstall",
      "TSLog",
      "TSInstallDefaults",
    },
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      vim.api.nvim_create_user_command("TSInstallDefaults", function()
        local installed = {}
        for _, lang in ipairs(ts.get_installed()) do
          installed[lang] = true
        end
        local missing = {}
        for _, lang in ipairs(default_parsers) do
          if not installed[lang] then
            table.insert(missing, lang)
          end
        end
        if #missing > 0 then
          ts.install(missing)
        else
          vim.notify("All default Treesitter parsers are already installed")
        end
      end, { desc = "Install default Treesitter parsers" })
    end,
  },
}
