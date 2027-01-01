return {
  {
    "mason-org/mason.nvim",
    cmd = {
      "Mason",
      "MasonInstall",
      "MasonUpdate",
      "MasonUninstall",
      "MasonLog",
    },
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)

      -- Automatically enable matching native lsp/<server>.lua right after :MasonInstall
      local ok, mr = pcall(require, "mason-registry")
      if ok then
        local map = require("config.lsp").mason_to_server
        mr:on("package:install:success", function(pkg)
          local server = map[pkg.name]
          if server then
            vim.schedule(function()
              vim.lsp.enable(server)
            end)
          end
        end)
      end
    end,
  },
}
