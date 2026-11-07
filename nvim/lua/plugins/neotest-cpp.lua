return {
  "nvim-neotest/neotest",
  dependencies = { "alfaix/neotest-gtest" },
  opts = function(_, opts)
    table.insert(opts.adapters, require("neotest-gtest").setup({}))
  end,
}
