return {
  {
    "bluz71/vim-moonfly-colors",
    name = "moonfly",
    lazy = false,
    priority = 1000,
    init = function()
      vim.g.moonflyNormalFloat = true
      vim.g.moonflyTerminalColors = true
      vim.g.moonflyTransparent = true
      vim.g.moonflyVirtualTextColor = true
    end,
    config = function()
      vim.cmd.colorscheme("moonfly")
    end,
  },
}
