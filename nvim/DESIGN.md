# Minimalist Neovim Configuration — Design Specification

> **Status:** Locked in (implementation-ready blueprint for a clean-context build).
> **Target Environment:** Neovim `v0.12+` (verified on `v0.12.6`), Linux / SSH / `tmux`, portable.
> **Workspace:** `/home/ely/Projects/nvim`

---

## 1. Goals & Architectural Principles

- Replace a bloated LazyVim-based setup with a **minimalist, transparent, robust** configuration built directly on `lazy.nvim` and **Neovim 0.12 native APIs** (`vim.lsp.config` / `vim.lsp.enable`, `vim.treesitter.start()`, `vim.snippet`, `vim.diagnostic.enable`, `vim.ui.clipboard.osc52`).
- **No framework magic**: clear, modular file layout where every option, keymap, autocmd, and plugin spec is explicit and easy to maintain.
- **Graceful degradation**: non-LSP external tools (formatters, linters, `debugpy`) are installed manually via `:Mason` as needed; missing tools must never error on save, open, or startup.
- **Deployment workflow**: develop and test side-by-side via `NVIM_APPNAME=nvim-min` (symlinking `/home/ely/Projects/nvim` to `~/.config/nvim-min`) before swapping `~/.config/nvim`.

---

## 2. Directory Structure

```text
/home/ely/Projects/nvim/
├── init.lua                    # Leader keys, require("config.*") & lazy.nvim setup
├── lua/
│   ├── config/
│   │   ├── options.lua         # Core vim.opt defaults, clipboard (OSC 52 + fallback), diagnostics
│   │   ├── keymaps.lua         # Core non-plugin keymaps (windows, buffers, toggles, quickfix)
│   │   ├── autocmds.lua        # Yank highlight, resize splits, checktime, close-with-q, csvview
│   │   ├── lazy.lua            # lazy.nvim bootstrap & clean setup options
│   │   └── python_env.lua      # Per-buffer uv / pixi / shell / system Python resolver
│   └── plugins/
│       ├── colorscheme.lua     # catppuccin/nvim (mocha, opaque)
│       ├── ui.lua              # lualine.nvim, mini.icons, which-key.nvim
│       ├── snacks.lua          # snacks.nvim (picker, explorer, lazygit, input, bigfile, quickfile)
│       ├── editor.lua          # mini.pairs, mini.ai, mini.surround, flash.nvim, ts-comments.nvim
│       ├── git.lua             # gitsigns.nvim
│       ├── treesitter.lua      # nvim-treesitter + nvim-treesitter-textobjects (main branch)
│       ├── lsp.lua             # nvim-lspconfig, mason.nvim, mason-lspconfig.nvim, vim.lsp.config
│       ├── completion.lua      # blink.cmp (super-tab, vim.snippet, dadbod SQL source)
│       ├── formatting.lua      # conform.nvim (format-on-save + toggle) & nvim-lint
│       ├── dap.lua             # nvim-dap, nvim-dap-python, nvim-dap-ui, nvim-nio, nvim-dap-virtual-text
│       └── tools.lua           # vim-dadbod, vim-dadbod-ui, vim-dadbod-completion, csvview.nvim
└── after/
    └── ftplugin/
        ├── python.lua          # 4 spaces
        ├── sql.lua             # 2 spaces
        ├── markdown.lua        # 2 spaces, wrap, linebreak, diagnostics OFF by default
        ├── yaml.lua            # 2 spaces
        ├── sh.lua              # 2 spaces (covers bash/sh)
        ├── lua.lua             # 2 spaces
        └── typst.lua           # 2 spaces, wrap, linebreak
```

---

## 3. Plugin Roster

### Included Plugins

| Category | Plugins | Key Configuration Notes |
|---|---|---|
| **Plugin Manager** | `folke/lazy.nvim` | Bootstrapped in `lua/config/lazy.lua`; lockfile committed; disable unused builtin rtp plugins (`gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin`, `netrwPlugin`). |
| **Theme** | `catppuccin/nvim` | `flavour = "mocha"`, `transparent_background = false`, `priority = 1000`, native integrations enabled (`blink_cmp`, `gitsigns`, `mason`, `mini`, `dap`, `dap_ui`, `snacks`, `treesitter`, `which_key`, `flash`). |
| **UI** | `nvim-lualine/lualine.nvim`, `echasnovski/mini.icons`, `folke/which-key.nvim` | `mini.icons` mocks `nvim-web-devicons` (`MiniIcons.mock_nvim_web_devicons()`). `which-key` uses clean group labels matching LazyVim muscle memory. |
| **Navigation / UI Utils** | `folke/snacks.nvim` | Enable **only**: `picker`, `explorer`, `lazygit`, `input`, `bigfile`, `quickfile`. Explicitly disable `indent`, `notifier`, `words`, `bufdelete`, `dashboard`, `scroll`, `statuscolumn`. |
| **Editing** | `echasnovski/mini.pairs`, `echasnovski/mini.ai`, `echasnovski/mini.surround`, `folke/flash.nvim`, `folke/ts-comments.nvim` | `flash.nvim` owns `s` / `S`; `mini.surround` uses `gs*` (`gsa`, `gsd`, `gsr`, `gsf`, `gsF`, `gsh`) to avoid colliding with `flash.nvim`. |
| **Git** | `lewis6991/gitsigns.nvim` | Inline signs, hunk navigation (`]h`/`[h`), staging/reset/preview/blame under `<leader>gh*`. |
| **Treesitter** | `nvim-treesitter/nvim-treesitter` (`main` branch), `nvim-treesitter/nvim-treesitter-textobjects` (`main` branch) | Neovim 0.12 compatible: enable syntax highlighting via `FileType` autocmd calling `pcall(vim.treesitter.start)` + treesitter indentation where appropriate. Ensure parsers: `python`, `sql`, `markdown`, `markdown_inline`, `yaml`, `bash`, `lua`, `luadoc`, `typst`, `csv`, `vim`, `vimdoc`, `query`, `regex`, `toml`, `json`, `diff`, `gitcommit`. |
| **LSP** | `neovim/nvim-lspconfig`, `mason-org/mason.nvim`, `mason-org/mason-lspconfig.nvim` | Use Neovim 0.12 native `vim.lsp.config()` + `vim.lsp.enable()`; `nvim-lspconfig` supplies server definitions. `mason-lspconfig` auto-installs the 7 LSP servers listed in Section 5. |
| **Completion** | `saghen/blink.cmp` | Keymap preset: `super-tab` (`<Tab>` accepts/cycles, `<S-Tab>` reverse). Uses native `vim.snippet` (no `LuaSnip`/`friendly-snippets`). Sources: `lsp`, `path`, `buffer`, plus `dadbod` (`vim_dadbod_completion.blink`) for `sql`/`mysql`/`plsql`. Auto-show documentation popup. |
| **Formatting & Linting** | `stevearc/conform.nvim`, `mfussenegger/nvim-lint` | `conform.nvim`: format-on-save enabled by default, toggleable via `<leader>uf`, manual format `<leader>cf`. `nvim-lint`: only `sqlfluff` (SQL) and `markdownlint-cli2` (Markdown); runs on `BufEnter`/`BufWritePost`/`InsertLeave` only if executable is found. |
| **Python DAP** | `mfussenegger/nvim-dap`, `mfussenegger/nvim-dap-python`, `rcarriga/nvim-dap-ui`, `nvim-neotest/nvim-nio`, `theHamsta/nvim-dap-virtual-text` | Auto-open `dap-ui` on session init and auto-close on terminate/exit. `dap-python` configured with `pytest` as test runner and Mason's `debugpy` adapter + `python_env.lua` for target interpreter. |
| **DB & CSV** | `tpope/vim-dadbod`, `kristijanhusak/vim-dadbod-ui`, `kristijanhusak/vim-dadbod-completion`, `hat0uma/csvview.nvim` | `dadbod-ui`: `db_ui_save_location = "~/.local/share/db_ui"`, `db_ui_use_nerd_fonts = 1`, toggle via `<leader>D`. `csvview.nvim`: auto-enabled on `.csv` / `.tsv` via `FileType` autocmd, manual toggle `<leader>uc`. |

### Explicitly Excluded (Do Not Include)

- **AI tools**: `copilot.lua`, `blink-copilot`, `claudecode.nvim`
- **LazyVim & UI/workflow bloat**: `LazyVim`, `noice.nvim`, `nui.nvim`, `trouble.nvim`, `bufferline.nvim`, `persistence.nvim`, `neo-tree.nvim`, `todo-comments.nvim`, `grug-far.nvim`, `nvim-ts-autotag`, `neogen`, `overseer.nvim`
- **Snippets & venv plugins**: `LuaSnip`, `friendly-snippets`, `venv-selector.nvim`
- **Extra language helpers not requested**: `lazydev.nvim`, `SchemaStore.nvim`, `sqls`
- **Extra themes**: `tokyonight.nvim`, `theme-hotreload`, and all extra colorscheme plugins
- **Notebooks, Markdown & Typst previews**: `molten-nvim`, `image.nvim`, `ipynb.nvim`, `markdown-preview.nvim`, `render-markdown.nvim`, `typst-preview.nvim`
- **Unused languages**: `R.nvim`, `dap-r`, `clangd_extensions.nvim`, `cmake-tools.nvim`
- **Test runners**: `neotest`, `neotest-python`, `neotest-gtest`, `neotest-testthat`
- **Tmux pane navigator plugins**: `vim-tmux-navigator`, `smart-splits.nvim` (keep native tmux prefix for panes)
- **Mason non-LSP auto-installers**: `mason-tool-installer.nvim` (non-LSP tools are installed manually via `:Mason`)

---

## 4. Core Options, UI, Diagnostics & Tmux Clipboard

### Editor Defaults (`lua/config/options.lua`)
- Leader: `<Space>`, LocalLeader: `\`
- Line numbers: `number = true`, `relativenumber = true`, `cursorline = true`, `signcolumn = "yes"`
- Indentation default: `expandtab = true`, `tabstop = 2`, `shiftwidth = 2`, `smartindent = true` (overridden per filetype in `after/ftplugin/`)
- Search: `ignorecase = true`, `smartcase = true`, `inccommand = "split"`
- Splits: `splitright = true`, `splitbelow = true`
- Files/undo: `undofile = true`, `swapfile = false`, `updatetime = 250`, `timeoutlen = 300`, `confirm = true`
- Display: `termguicolors = true`, `scrolloff = 6`, `sidescrolloff = 8`, `wrap = false`, `laststatus = 3` (global statusline), `showmode = false` (shown in `lualine`)

### Diagnostics
- Global `vim.diagnostic.config`:
  - Compact `virtual_text` (`spacing = 2`, `source = "if_many"`, `prefix = "●"`)
  - Signs enabled, `underline = true`, `update_in_insert = false`, `severity_sort = true`
  - Float window with rounded border (`<leader>cd` to open)
- **Markdown override**: in `after/ftplugin/markdown.lua`, call `vim.diagnostic.enable(false, { bufnr = 0 })` so diagnostics are **off by default** on Markdown buffers. Users can toggle diagnostics on/off for the current buffer at any time with `<leader>ud`.

### Lualine Layout
- Theme: `catppuccin`
- Sections:
  - `lualine_a`: `mode`
  - `lualine_b`: `branch`, `diff`
  - `lualine_c`: `filename` (`path = 1`, relative path), `diagnostics`
  - `lualine_x`: cached active Python env indicator (shown only when `bo.filetype == "python"`), `filetype`
  - `lualine_y`: `progress`
  - `lualine_z`: `location`

### Tmux & Clipboard Integration
- `vim.opt.clipboard = "unnamedplus"`
- Configure `vim.g.clipboard` so **copy** uses Neovim's built-in OSC 52 (`vim.ui.clipboard.osc52.copy("+")` / `"*"`) — which updates **both** the tmux paste buffer and the outer terminal's system clipboard locally and over SSH when tmux has `set -g set-clipboard on`.
- Configure **paste** to use a non-blocking local source so `p` / `"+p` never hangs waiting on an OSC 52 terminal query:
  1. If `WAYLAND_DISPLAY` and `wl-paste` exist: `wl-paste --no-newline`
  2. Else if `TMUX` exists: `tmux save-buffer -`
  3. Else if `DISPLAY` and `xclip` exist: `xclip -o -selection clipboard`
  4. Else: internal Neovim register fallback (returns current unnamed/plus register content cleanly without blocking over SSH).
- Note for user's `~/.tmux.conf` (documented in README/comments): `set -g set-clipboard on`.

---

## 5. Languages, Tooling & Indentation

| Language | Filetypes | Indent / Buffer Options | LSP (`mason-lspconfig` auto-install) | Formatter (`conform.nvim`) | Linter |
|---|---|---|---|---|---|
| **Python** | `python` | 4 spaces | `pyright`, `ruff` | `ruff_organize_imports`, `ruff_format` | `ruff` + `pyright` (LSP) |
| **SQL** | `sql`, `mysql`, `plsql` | 2 spaces | *(none; `vim-dadbod-completion`)* | `sqlfluff` (`--dialect postgres` unless `.sqlfluff` present) | `sqlfluff` (`nvim-lint`) |
| **Markdown** | `markdown` | 2 spaces, `wrap`, `linebreak`, `spell = false`, **diagnostics off by default** | `marksman` | `prettier` | `markdownlint-cli2` (`nvim-lint`) |
| **YAML** | `yaml` | 2 spaces | `yamlls` | `prettier` | `yamlls` (LSP) |
| **Bash/sh** | `sh`, `bash` | 2 spaces | `bashls` | `shfmt` | `shellcheck` (automatically via `bashls` when installed) |
| **Lua** | `lua` | 2 spaces | `lua_ls` (with `vim.env.VIMRUNTIME` in `workspace.library`, `globals = { "vim" }`) | `stylua` | `lua_ls` (LSP) |
| **Typst** | `typst` | 2 spaces, `wrap`, `linebreak`, `spell = false` | `tinymist` (`formatterMode = "typstyle"`) | `tinymist` (LSP fallback via `conform`) | `tinymist` (LSP) |

### Mason Tooling Split
- **Auto-installed via `mason-lspconfig.nvim` (`ensure_installed`)**: `pyright`, `ruff`, `lua_ls`, `yamlls`, `bashls`, `marksman`, `tinymist`.
- **Manually installed via `:Mason` as needed**: `stylua`, `shfmt`, `shellcheck`, `prettier`, `sqlfluff`, `markdownlint-cli2`, `debugpy`.
  - `conform.nvim` checks/falls back cleanly (`lsp_format = "fallback"` where appropriate, no error popups on missing formatters if `notify_on_error = false` or guarded).
  - `nvim-lint` guards each linter with `vim.fn.executable(...) == 1` (checking Mason's bin path, which `mason.nvim` prepends to `PATH`) so missing `sqlfluff`/`markdownlint-cli2` never throws errors.

### SQL (`sqlfluff`) Dialect Rule
- If a `.sqlfluff` (or `setup.cfg`/`pyproject.toml` with `[tool.sqlfluff]`) exists upward from the buffer, let `sqlfluff` use the project's config untouched.
- Otherwise pass `--dialect postgres` as the default for both `conform.nvim` (`sqlfluff`) and `nvim-lint` (`sqlfluff`).

---

## 6. Python `uv` / `pixi` Environment Resolver (`lua/config/python_env.lua`)

### Resolution Priority (per buffer, walking upward from the file's directory)
1. **Nearest project environment**: walk upward from `buf_dir` checking each directory for:
   - `.venv/bin/python` (`uv` / standard venv) -> kind `"uv"` / label `".venv"`
   - `.pixi/envs/default/bin/python` (`pixi`) -> kind `"pixi"` / label `"pixi:default"`
   *(If both exist in the same directory, prefer `.pixi/envs/default` if `pixi.toml` is present and `uv.lock` is not; otherwise prefer `.venv`.)*
2. **Active shell environment**:
   - `$VIRTUAL_ENV/bin/python` -> label `"venv:<basename>"`
   - `$CONDA_PREFIX/bin/python` -> label `"conda:<basename>"`
3. **System fallback**:
   - `vim.fn.exepath("python3")` or `vim.fn.exepath("python")` -> label `"system"`

### Caching & Integrations
- Cache resolved env on `vim.b.python_env` (populated on `FileType python` / `BufEnter` for Python buffers) so `lualine` does zero filesystem I/O during redraws.
- **`pyright`**:
  - In `vim.lsp.config("pyright", { ... })`:
    - `before_init(params, config)` resolves the Python interpreter for `config.root_dir` via `python_env.resolve(config.root_dir)` and sets `config.settings.python.pythonPath`.
    - `settings.pyright.disableOrganizeImports = true` (delegated to `ruff`).
- **`ruff`**:
  - Disable `hoverProvider` on `ruff` client attach (`client.server_capabilities.hoverProvider = false`) so `K` always shows `pyright`'s type hover.
- **`nvim-dap-python`**:
  - Adapter launched using Mason's `debugpy` python (`$MASON/packages/debugpy/venv/bin/python`, falling back cleanly if not installed yet).
  - `require("dap-python").resolve_python = function()` returns `python_env.resolve_buf(0).python` so debugged scripts and `pytest` runs execute inside the buffer's `uv` or `pixi` environment even when `debugpy` is not installed in that project.

---

## 7. Keymap Specification (LazyVim-Compatible + `which-key.nvim`)

### `which-key.nvim` Groups
- `<leader>b` — Buffers
- `<leader>c` — Code / LSP
- `<leader>d` — Debug (DAP)
- `<leader>f` — Find / Files
- `<leader>g` — Git
- `<leader>gh` — Git Hunks
- `<leader>s` — Search
- `<leader>u` — UI / Toggles
- `<leader>x` — Diagnostics / Quickfix

### Core & Navigation
| Key | Mode | Action |
|---|---|---|
| `<C-h/j/k/l>` | `n` | Move between Neovim windows |
| `<S-h>` / `<S-l>` | `n` | Previous / next buffer (`:bprevious` / `:bnext`) |
| `<leader>bd` | `n` | Delete current buffer (`:bdelete`) |
| `<Esc>` | `n` | Clear search highlight (`:nohlsearch`) |
| `<` / `>` | `v` | Indent and keep visual selection |
| `s` / `S` | `n,x,o` | `flash.nvim` jump / treesitter jump |
| `gsa`/`gsd`/`gsr`/`gsf`/`gsh` | `n,x` | `mini.surround` add / delete / replace / find / highlight |

### Snacks (`picker`, `explorer`, `lazygit`)
| Key | Mode | Action |
|---|---|---|
| `<leader><space>` / `<leader>ff` | `n` | Find files (`Snacks.picker.files()`) |
| `<leader>fr` | `n` | Recent files (`Snacks.picker.recent()`) |
| `<leader>fb` / `<leader>,` | `n` | Buffers (`Snacks.picker.buffers()`) |
| `<leader>e` | `n` | Toggle file explorer (`Snacks.explorer()`) |
| `<leader>sg` / `<leader>/` | `n` | Live grep (`Snacks.picker.grep()`) |
| `<leader>sw` | `n,x` | Grep word / selection (`Snacks.picker.grep_word()`) |
| `<leader>sh` | `n` | Help pages (`Snacks.picker.help()`) |
| `<leader>sk` | `n` | Keymaps (`Snacks.picker.keymaps()`) |
| `<leader>sd` / `<leader>xx` | `n` | Workspace diagnostics (`Snacks.picker.diagnostics()`) |
| `<leader>sD` / `<leader>xX` | `n` | Buffer diagnostics (`Snacks.picker.diagnostics_buffer()`) |
| `<leader>ss` | `n` | Document LSP symbols (`Snacks.picker.lsp_symbols()`) |
| `<leader>sS` | `n` | Workspace LSP symbols (`Snacks.picker.lsp_workspace_symbols()`) |
| `<leader>gg` | `n` | Lazygit (`Snacks.lazygit()`) |
| `<leader>gs` | `n` | Git status (`Snacks.picker.git_status()`) |
| `<leader>gd` | `n` | Git diff hunks (`Snacks.picker.git_diff()`) |
| `<leader>gl` | `n` | Git log (`Snacks.picker.git_log()`) |

### LSP & Formatting (LSP maps attached via `LspAttach`)
| Key | Mode | Action |
|---|---|---|
| `gd` | `n` | Go to definition (`Snacks.picker.lsp_definitions()`) |
| `gr` | `n` | References (`Snacks.picker.lsp_references()`) |
| `gI` | `n` | Go to implementation (`Snacks.picker.lsp_implementations()`) |
| `gy` | `n` | Go to type definition (`Snacks.picker.lsp_type_definitions()`) |
| `K` | `n` | Hover documentation (`vim.lsp.buf.hover()`) |
| `<leader>cr` | `n` | Rename symbol (`vim.lsp.buf.rename()`, uses `snacks.input`) |
| `<leader>ca` | `n,v` | Code action (`vim.lsp.buf.code_action()`) |
| `<leader>cd` | `n` | Line diagnostics float (`vim.diagnostic.open_float()`) |
| `]d` / `[d` | `n` | Next / previous diagnostic |
| `<leader>cf` | `n,v` | Format buffer/range (`conform.format()`) |

### Git Hunks (`gitsigns.nvim`)
| Key | Mode | Action |
|---|---|---|
| `]h` / `[h` | `n` | Next / previous git hunk |
| `<leader>ghs` | `n,v` | Stage hunk |
| `<leader>ghr` | `n,v` | Reset hunk |
| `<leader>ghS` / `<leader>ghR` | `n` | Stage / reset buffer |
| `<leader>ghp` | `n` | Preview hunk inline |
| `<leader>ghb` | `n` | Blame line (full) |

### Debugging (Python DAP)
| Key | Mode | Action |
|---|---|---|
| `<leader>db` | `n` | Toggle breakpoint |
| `<leader>dB` | `n` | Conditional breakpoint |
| `<leader>dc` | `n` | Continue / start debugging |
| `<leader>di` | `n` | Step into |
| `<leader>do` | `n` | Step over |
| `<leader>dO` | `n` | Step out |
| `<leader>dt` | `n` | Terminate session |
| `<leader>du` | `n` | Toggle `dap-ui` |
| `<leader>de` | `n,v` | Evaluate expression (`dapui.eval()`) |
| `<leader>dm` | `n` | Debug nearest pytest method (`dap-python.test_method()`, Python only) |
| `<leader>df` | `n` | Debug pytest class (`dap-python.test_class()`, Python only) |

### Database, CSV & Toggles
| Key | Mode | Action |
|---|---|---|
| `<leader>D` | `n` | Toggle `vim-dadbod-ui` (`:DBUIToggle`) |
| `<leader>uf` | `n` | Toggle format-on-save (buffer/global) |
| `<leader>ud` | `n` | Toggle diagnostics for current buffer |
| `<leader>us` | `n` | Toggle spellcheck for current buffer |
| `<leader>uw` | `n` | Toggle line wrap for current buffer |
| `<leader>uc` | `n` | Toggle `csvview.nvim` (`:CsvViewToggle`) |

---

## 8. Verification Plan (Post-Build)

1. **Isolated test mount**: symlink `/home/ely/Projects/nvim` -> `~/.config/nvim-min` and run `NVIM_APPNAME=nvim-min nvim`.
2. **Clean headless startup**: verify zero errors/warnings on startup (`NVIM_APPNAME=nvim-min nvim --headless "+Lazy! sync" +qa`).
3. **Health checks**: run `:checkhealth vim.lsp`, `:checkhealth blink.cmp`, `:checkhealth snacks`, `:checkhealth nvim-treesitter`, `:checkhealth conform`.
4. **Python env tests**: test `python_env.lua` across (a) a `uv` `.venv` dir, (b) a `pixi` `.pixi/envs/default` dir, (c) an active `$VIRTUAL_ENV`, and (d) a bare directory with no env (clean fallback to system Python).
5. **Markdown diagnostics check**: open a `.md` file and confirm `vim.diagnostic.is_enabled({ bufnr = 0 }) == false`, then verify `<leader>ud` toggles it on.
6. **CSV & Dadbod check**: open a `.csv` file (auto-enables `csvview`) and open `<leader>D` (`DBUIToggle`).
7. **Tmux yank check**: inside `tmux`, yank text in Neovim and confirm it pastes both in tmux (`prefix ]`) and in the terminal (`Ctrl+Shift+V`).
