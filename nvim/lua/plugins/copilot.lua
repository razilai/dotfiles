-- Copilot is loaded but OFF by default.
-- <leader>cX (:Copilot enable) turns it on, <leader>cx (:Copilot disable) turns it off.
return {
  {
    "zbirenbaum/copilot.lua",
    config = function(_, opts)
      require("copilot").setup(opts)
      require("copilot.command").disable()
    end,
  },
}
