local map = vim.keymap.set

-- Window navigation (native tmux prefix kept for tmux panes)
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Keep visual selection when indenting
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Diagnostics & Quickfix
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })
map("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })

-- UI / Buffer Toggles
map("n", "<leader>uf", function()
  if vim.b.disable_autoformat ~= nil then
    vim.b.disable_autoformat = nil
  end
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled") .. " (global)")
end, { desc = "Toggle format on save (global)" })

map("n", "<leader>uF", function()
  local current = vim.b.disable_autoformat
  if current == nil then
    current = vim.g.disable_autoformat or false
  end
  vim.b.disable_autoformat = not current
  vim.notify("Format on save " .. (vim.b.disable_autoformat and "disabled" or "enabled") .. " (buffer)")
end, { desc = "Toggle format on save (buffer)" })

map("n", "<leader>ud", function()
  local enabled = vim.diagnostic.is_enabled({ bufnr = 0 })
  vim.diagnostic.enable(not enabled, { bufnr = 0 })
  vim.notify("Diagnostics " .. (enabled and "disabled" or "enabled") .. " (buffer)")
end, { desc = "Toggle diagnostics (buffer)" })

map("n", "<leader>us", function()
  vim.opt_local.spell = not vim.opt_local.spell:get()
  vim.notify("Spellcheck " .. (vim.opt_local.spell:get() and "enabled" or "disabled") .. " (buffer)")
end, { desc = "Toggle spellcheck (buffer)" })

map("n", "<leader>uw", function()
  vim.opt_local.wrap = not vim.opt_local.wrap:get()
  vim.notify("Line wrap " .. (vim.opt_local.wrap:get() and "enabled" or "disabled") .. " (buffer)")
end, { desc = "Toggle line wrap (buffer)" })
