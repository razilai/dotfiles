return {
  {
    "rcarriga/nvim-dap-ui",
    keys = {
      { "<leader>du", false },
    },
  },
  {
    "mfussenegger/nvim-dap",
    keys = {
      { "<leader>dO", false },
      { "<leader>do", false },
      {
        "<leader>dd",
        function()
          -- "file" config only exists for python (nvim-dap-python)
          if vim.bo.filetype == "python" then
            vim.cmd("DapNew file")
          else
            require("dap").continue()
          end
        end,
        desc = "Run/Debug File",
      },
      {
        "<leader>do",
        function()
          require("dap").step_over()
        end,
        desc = "Step Over",
      },
      {
        "<leader>du",
        function()
          require("dap").step_out()
        end,
        desc = "Step Out",
      },
    },
  },
}
