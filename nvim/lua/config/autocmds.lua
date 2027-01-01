local function augroup(name)
  return vim.api.nvim_create_augroup("nvim_min_" .. name, { clear = true })
end

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Reload files changed outside of Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- Close auxiliary windows with `q`
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "checkhealth",
    "dbout",
    "help",
    "lspinfo",
    "man",
    "notify",
    "qf",
    "startuptime",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", {
      buffer = event.buf,
      silent = true,
      desc = "Close window",
    })
  end,
})

-- Cache resolved Python environment on Python buffers for zero-IO lualine redraws
vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
  group = augroup("python_env"),
  callback = function(event)
    if vim.bo[event.buf].filetype == "python" then
      require("config.python_env").update_buf(event.buf)
    end
  end,
})

-- Auto-enable csvview on CSV / TSV files
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("csvview"),
  pattern = { "csv", "tsv" },
  callback = function(event)
    local ok, csvview = pcall(require, "csvview")
    if ok then
      csvview.enable(event.buf)
    end
  end,
})

-- Enable Neovim 0.12 native treesitter highlighting (nvim-treesitter stays lazy-loaded)
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("treesitter"),
  callback = function(event)
    pcall(vim.treesitter.start, event.buf)
  end,
})
