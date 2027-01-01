# requirements

## Goal

- Creating a minimalist, robust nvim configuration, to replace my LazyVim based config.
- The config will be based on sensible defaults and clear file structure.

## Languages

- The filetypes and languages that should be addressed are: python, sql, markdown, yaml, bash, lua, typst,

- each should have appropriate, standard indentation and autoformatting.

### Python

- python environments will be setup using either `uv` or `pixi`.
- entering a python file should use the appropriate environment for that folder automatically, managed either by uv or pixi.
- if a pro

## Environment

- nvim will start often within a tmux session.
- yank inside nvim should carry over to the tmux session terminal

## Plugins

### Include

- **Theme & UI**
  - `catppuccin/nvim` (single dark theme)
  - `lualine.nvim`
  - `mini.icons`
  - `snacks.nvim`: `picker` (files, grep, git status/diff/log, LSP), `explorer`, `lazygit`, `input` (for LSP rename)
- **Editing & Navigation**
  - `mini.pairs`
  - `mini.ai`
  - `mini.surround`
  - `flash.nvim`
  - `ts-comments.nvim`
- **Git**
  - `gitsigns.nvim` (inline hunks, blame, staging/reset)
  - `snacks.lazygit` & `snacks.picker` git pickers (status, diff, log)
- **LSP, Completion, Formatting & Linting**
  - `nvim-lspconfig`
  - `mason.nvim` + `mason-lspconfig.nvim`
  - `blink.cmp`
  - `nvim-treesitter` + `nvim-treesitter-textobjects`
  - `conform.nvim`
  - `nvim-lint`
- **Debugging (Python)**
  - `nvim-dap`
  - `nvim-dap-python` (with `debugpy` via `mason`)
  - `nvim-dap-ui` (+ `nvim-nio` dependency)
  - `nvim-dap-virtual-text`
- **Database & Filetype Tools**
  - `vim-dadbod` + `vim-dadbod-ui`
  - `csvview.nvim`

### Do Not Include

- **AI tools**: `copilot.lua`, `blink-copilot`, `claudecode.nvim`
- **LazyVim & UI/workflow bloat**: `LazyVim`, `noice.nvim`, `nui.nvim`, `which-key.nvim`, `trouble.nvim`, `bufferline.nvim`, `persistence.nvim`, `neo-tree.nvim`, `todo-comments.nvim`, `grug-far.nvim`, `nvim-ts-autotag`, `neogen`, `overseer.nvim`
- **Snippets & venv plugins**: `LuaSnip`, `friendly-snippets`, `venv-selector.nvim`
- **Extra themes**: `tokyonight.nvim`, `theme-hotreload`, and all 13 other colorscheme plugins from `all-themes.lua`
- **Notebooks, Markdown & Typst previews**: `molten-nvim`, `image.nvim`, `ipynb.nvim`, `markdown-preview.nvim`, `render-markdown.nvim`, `typst-preview.nvim`
- **Unused languages**: `R.nvim`, `dap-r`, `clangd_extensions.nvim`, `cmake-tools.nvim`
- **Test runner stack**: `neotest`, `neotest-python`, `neotest-gtest`, `neotest-testthat`
