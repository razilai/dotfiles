# dotfiles

Portable config for my core tools, taken from my Omarchy (Arch) machine and
aimed at macOS. This repo only holds **deltas**: install each app the normal
way, then copy these files on top. The Linux machine is unchanged by it.

## Use on a new Mac

```sh
# 1. Install the apps
brew install neovim lazygit git-delta yazi zoxide fd ripgrep fzf jq imagemagick
brew install --cask ghostty visual-studio-code font-jetbrains-mono-nerd-font
brew tap zegervdb/zathura && brew install zathura zathura-pdf-mupdf   # see tap README for the plugin symlink step

# 2. Standard LazyVim install
git clone https://github.com/LazyVim/starter ~/.config/nvim && rm -rf ~/.config/nvim/.git

# 3. Copy configs (backs up anything it replaces as *.bak.<timestamp>)
./install.sh --dry-run   # preview
./install.sh             # or: ./install.sh nvim yazi ...

# 4. Shell: add to ~/.zshrc
[ -f ~/.config/shell/aliases.zsh ] && source ~/.config/shell/aliases.zsh
```

Then start `nvim` once so lazy.nvim installs the extras and plugins.

## What goes where

| Repo | macOS destination |
|------|-------------------|
| `ghostty/config` | `~/.config/ghostty/config` |
| `lazygit/config.yml` | `~/Library/Application Support/lazygit/config.yml` |
| `yazi/*` | `~/.config/yazi/` (then `ya pkg install` pulls the plugins and flavor) |
| `nvim/**` | layered over the LazyVim starter in `~/.config/nvim/` |
| `zathura/zathurarc` | `~/.config/zathura/zathurarc` |
| `vscode/settings.json` | `~/Library/Application Support/Code/User/settings.json` |
| `vscode/extensions.txt` | installed with `code --install-extension` |
| `shell/aliases.zsh` | `~/.config/shell/aliases.zsh` (`lg`, zoxide `cd`, yazi `y`, `gpass`) |

## Differences from the Linux files

These files are **copied unchanged**: lazygit, yazi, zathura, VS Code settings, and most of nvim.

Changes for macOS:

- **ghostty**: the Omarchy theme include became the tokyo-night colors written out in the file.
  Removed Linux-only settings (`gtk-toolbar-style`, `async-backend = epoll`), the
  Insert-key copy/paste binds and the Hyprland resize-split chords.
  Font size went from 11 to 13, because macOS draws the same point size smaller.
- **nvim**:
  - Removed Omarchy's theme-switching code (`all-themes.lua`, `omarchy-theme-hotreload.lua`,
    `theme.lua` symlink) and `remote_clipboard.lua`, which needs Wayland and `/proc`.
  - Added `colorscheme.lua`, which sets tokyonight-night directly.
  - Kept Omarchy's settings that also work on macOS: transparency, transparent lualine,
    no scroll animation, no news popup.
  - In `options.lua`, the conda Python path is now found at startup
    (`~/miniconda3`, then the Homebrew cask, then `/opt/miniconda3`), and `venv.lua` uses it.
  - Not included: `lazy-lock.json`. The new machine resolves its own plugin versions.
- **vscode/extensions.txt**: theme extensions that Omarchy installed are commented out.
- **shell**: `gpass` uses `pbcopy` instead of `wl-copy`.

VS Code settings still contain Linux paths (`python.analysis.extraPaths`, `markdown.marp.themes`)
and `"update.mode": "none"`. Change these on the Mac if needed.
