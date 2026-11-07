-- Static replacement for Omarchy's theme.lua symlink (current Omarchy theme: tokyo-night).
return {
  {
    "folke/tokyonight.nvim",
    priority = 1000,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight-night",
    },
  },
}
