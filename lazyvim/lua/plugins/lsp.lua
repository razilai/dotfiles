return {
  {
    "saghen/blink.cmp",
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    opts = {
      appearance = {
        use_nvim_cmp_as_default = false,
        nerd_font_variant = "mono",
      },
      completion = {
        accept = {
          auto_brackets = {
            enabled = true,
          },
        },
        menu = {
          draw = {
            treesitter = { "lsp" },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
      },

      signature = { enabled = true },

      sources = {
        compat = {},
      },
      cmdline = {
        enabled = false,
      },

      keymap = {
        preset = "super-tab",
        ["<C-y>"] = { "select_and_accept" },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- pyright is configured by the lang.python extra
      opts.diagnostics = {
        underline = true, -- underline problem text
        update_in_insert = false, -- show diagnostics while typing
        severity_sort = true, -- sort by severity in quickfix
        virtual_text = false,
        float = {
          border = "rounded", -- floating window border
          source = "always", -- always show source in float
          header = "", -- no header text
          prefix = "", -- no prefix
        },
      }
    end,
  },
}
