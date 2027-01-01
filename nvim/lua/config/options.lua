local opt = vim.opt

-- Disable unused remote host providers for faster startup
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Prepend Mason's bin directory to PATH so mason.nvim can stay lazy-loaded
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
local path_sep = vim.fn.has("win32") == 1 and ";" or ":"
if not (vim.env.PATH or ""):find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. path_sep .. (vim.env.PATH or "")
end

-- Line numbers & gutter
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"

-- Default indentation (overridden per filetype in after/ftplugin/)
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Files, undo & responsiveness
opt.undofile = true
opt.swapfile = false
opt.updatetime = 250
opt.timeoutlen = 300
opt.confirm = true

-- Display
opt.termguicolors = true
opt.scrolloff = 20
opt.sidescrolloff = 8
opt.wrap = false
opt.laststatus = 3
opt.showmode = false

-- Clipboard: OSC 52 for copy + non-blocking local paste fallback.
-- Works locally and over SSH/tmux (ensure `~/.tmux.conf` has: `set -g set-clipboard on`).
opt.clipboard = "unnamedplus"

local osc52 = require("vim.ui.clipboard.osc52")
local paste_cache = {
  ["+"] = { {}, "v" },
  ["*"] = { {}, "v" },
}

local function make_copy(reg)
  local osc52_copy = osc52.copy(reg)
  return function(lines, regtype)
    paste_cache[reg] = { lines, regtype }
    pcall(osc52_copy, lines, regtype)
  end
end

local function make_paste(reg)
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-paste") == 1 then
    return { "wl-paste", "--no-newline" }
  elseif vim.env.TMUX and vim.fn.executable("tmux") == 1 then
    return { "tmux", "save-buffer", "-" }
  elseif vim.env.DISPLAY and vim.fn.executable("xclip") == 1 then
    return { "xclip", "-o", "-selection", reg == "*" and "primary" or "clipboard" }
  end
  return function()
    return paste_cache[reg]
  end
end

vim.g.clipboard = {
  name = "OSC 52 + local paste",
  copy = {
    ["+"] = make_copy("+"),
    ["*"] = make_copy("*"),
  },
  paste = {
    ["+"] = make_paste("+"),
    ["*"] = make_paste("*"),
  },
}

-- Diagnostics (global defaults; Markdown buffers disable diagnostics in after/ftplugin/markdown.lua)
vim.diagnostic.config({
  virtual_text = {
    spacing = 2,
    source = "if_many",
    prefix = "●",
  },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "if_many",
  },
})
