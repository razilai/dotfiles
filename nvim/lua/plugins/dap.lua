return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "mfussenegger/nvim-dap-python",
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end,
        desc = "Conditional breakpoint",
      },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue / start debugging" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate session" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle DAP UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Evaluate expression" },
      {
        "<leader>dm",
        function()
          require("dap-python").test_method()
        end,
        ft = "python",
        desc = "Debug nearest pytest method",
      },
      {
        "<leader>df",
        function()
          require("dap-python").test_class()
        end,
        ft = "python",
        desc = "Debug pytest class",
      },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()
      require("nvim-dap-virtual-text").setup()

      -- Auto-open and auto-close dap-ui with debug sessions
      dap.listeners.after.event_initialized.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end

      -- Configure Python DAP using Mason's debugpy adapter + per-buffer python_env resolver
      local dap_python = require("dap-python")
      local mason_root = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
      local debugpy_python = mason_root .. "/packages/debugpy/venv/bin/python"
      if vim.fn.executable(debugpy_python) == 1 then
        dap_python.setup(debugpy_python)
      else
        dap_python.setup("python3")
      end

      dap_python.test_runner = "pytest"
      dap_python.resolve_python = function()
        return require("config.python_env").resolve_buf(0).python
      end
    end,
  },
}
