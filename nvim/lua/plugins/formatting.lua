local function file_contains(path, pattern)
  local fd = io.open(path, "r")
  if not fd then
    return false
  end
  local content = fd:read("*a")
  fd:close()
  return content ~= nil and content:find(pattern, 1, true) ~= nil
end

--- Check whether a project-local sqlfluff config exists upward from `bufnr`.
---@param bufnr integer
---@return boolean
local function has_sqlfluff_config(bufnr)
  local name = vim.api.nvim_buf_get_name(bufnr)
  local start_dir = (name ~= "" and vim.fs.dirname(name)) or vim.uv.cwd()

  if #vim.fs.find(".sqlfluff", { path = start_dir, upward = true }) > 0 then
    return true
  end
  for _, cfg in ipairs(vim.fs.find({ "pyproject.toml", "setup.cfg" }, { path = start_dir, upward = true })) do
    if file_contains(cfg, "[tool.sqlfluff") then
      return true
    end
  end
  return false
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        mode = { "n", "v" },
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format buffer/range",
      },
    },
    opts = {
      notify_on_error = false,
      notify_no_formatters = false,
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        sql = { "sqlfluff" },
        mysql = { "sqlfluff" },
        plsql = { "sqlfluff" },
        markdown = { "prettier" },
        yaml = { "prettier" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        lua = { "stylua" },
        typst = { lsp_format = "prefer" },
      },
      formatters = {
        sqlfluff = {
          condition = function()
            return vim.fn.executable("sqlfluff") == 1
          end,
          args = function(_, ctx)
            if has_sqlfluff_config(ctx.buf) then
              return { "fix", "-" }
            end
            return { "fix", "--dialect", "postgres", "-" }
          end,
        },
        prettier = {
          condition = function()
            return vim.fn.executable("prettier") == 1
          end,
        },
        shfmt = {
          condition = function()
            return vim.fn.executable("shfmt") == 1
          end,
        },
        stylua = {
          condition = function()
            return vim.fn.executable("stylua") == 1
          end,
        },
      },
      format_on_save = function(bufnr)
        if vim.b[bufnr].disable_autoformat ~= nil then
          if vim.b[bufnr].disable_autoformat then
            return
          end
        elseif vim.g.disable_autoformat then
          return
        end
        return {
          timeout_ms = 1000,
          lsp_format = "fallback",
        }
      end,
    },
  },
}
