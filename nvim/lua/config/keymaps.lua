-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("i", "jk", "<Esc>", { noremap = true, silent = true })

vim.keymap.set("n", "<leader>cx", ":Copilot disable<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>cX", ":Copilot enable<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>tp", ":TypstPreview<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>tc", ":CsvViewToggle<CR>", { noremap = true, silent = true })
