-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.scrolloff = 20
vim.opt.number = true
vim.opt.relativenumber = true
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#ff9e64", bold = true })
vim.api.nvim_set_hl(0, "LineNr", { fg = "#565f89" })

-- Python host for remote plugins (molten). First conda install found wins.
for _, base in ipairs({
  "~/miniconda3",
  "/opt/homebrew/Caskroom/miniconda/base",
  "/opt/miniconda3",
}) do
  local py = vim.fn.expand(base .. "/bin/python")
  if vim.fn.executable(py) == 1 then
    vim.g.python3_host_prog = py
    vim.g.conda_base = vim.fn.expand(base)
    break
  end
end

vim.g.lazyvim_python_lsp = "pyright"

vim.opt.list = true
vim.opt.listchars = {
  space = " ", -- spaces as middle dots
  tab = ">-", -- tabs as >-
  trail = " ", -- trailing spaces
}
