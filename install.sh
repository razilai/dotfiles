#!/usr/bin/env bash
# Copy these dotfiles into place on a fresh machine (macOS target, Linux works too).
# Install the apps first. Safe to re-run: identical files are skipped, differing
# ones are moved to <file>.bak.<timestamp> before being replaced.
#
#   ./install.sh                 # everything
#   ./install.sh nvim yazi       # only some tools
#   ./install.sh --dry-run       # show what would change
#
# Tools: ghostty lazygit yazi nvim zathura vscode shell
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
DRY=0
TOOLS=()

for arg in "$@"; do
  case "$arg" in
    --dry-run | -n) DRY=1 ;;
    -h | --help) sed -n '2,10p' "$0"; exit 0 ;;
    *) TOOLS+=("$arg") ;;
  esac
done
[ ${#TOOLS[@]} -eq 0 ] && TOOLS=(ghostty lazygit yazi nvim zathura vscode shell)

if [ "$(uname -s)" = Darwin ]; then
  VSCODE_USER="$HOME/Library/Application Support/Code/User"
  # lazygit only uses XDG on macOS when XDG_CONFIG_HOME is set
  LAZYGIT_DIR="${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/lazygit}"
  LAZYGIT_DIR="${LAZYGIT_DIR:-$HOME/Library/Application Support/lazygit}"
else
  VSCODE_USER="$CFG/Code/User"
  LAZYGIT_DIR="$CFG/lazygit"
fi

have() { command -v "$1" >/dev/null 2>&1; }
run() { if [ "$DRY" = 1 ]; then echo "  would run: $*"; else "$@"; fi; }

# place <repo-relative-src> <absolute-dest>
place() {
  local src="$DOTFILES/$1" dest="$2"
  if [ -f "$dest" ] && cmp -s "$src" "$dest"; then
    echo "  = $dest"
    return
  fi
  if [ "$DRY" = 1 ]; then
    echo "  would copy -> $dest"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$STAMP"
    echo "  backup: $dest.bak.$STAMP"
  fi
  cp "$src" "$dest"
  echo "  + $dest"
}

# place_tree <repo-dir> <dest-dir>: place every file under repo-dir
place_tree() {
  local f
  (cd "$DOTFILES/$1" && find . -type f | sort) | while read -r f; do
    f="${f#./}"
    place "$1/$f" "$2/$f"
  done
}

install_ghostty() { place ghostty/config "$CFG/ghostty/config"; }

install_lazygit() {
  place lazygit/config.yml "$LAZYGIT_DIR/config.yml"
  have delta || echo "  note: diff renderer needs delta (brew install git-delta)"
}

install_yazi() {
  place_tree yazi "$CFG/yazi"
  if have ya; then
    run ya pkg install # fetch plugins/flavors pinned in package.toml
  else
    echo "  note: 'ya' not found; run 'ya pkg install' after installing yazi"
  fi
}

install_nvim() {
  if [ ! -f "$CFG/nvim/lua/config/lazy.lua" ]; then
    echo "  skip: LazyVim starter not found in $CFG/nvim. Install it first:"
    echo "    git clone https://github.com/LazyVim/starter $CFG/nvim && rm -rf $CFG/nvim/.git"
    return
  fi
  place_tree nvim "$CFG/nvim"
  echo "  note: start nvim once so lazy.nvim installs the extras/plugins"
}

install_zathura() { place zathura/zathurarc "$CFG/zathura/zathurarc"; }

install_vscode() {
  place vscode/settings.json "$VSCODE_USER/settings.json"
  if ! have code; then
    echo "  note: 'code' not on PATH (VS Code > Cmd+Shift+P > 'Shell Command: Install code'); re-run to add extensions"
    return
  fi
  local installed ext
  installed="$(code --list-extensions | tr '[:upper:]' '[:lower:]')"
  grep -Ev '^[[:space:]]*(#|$)' "$DOTFILES/vscode/extensions.txt" | while read -r ext; do
    if printf '%s\n' "$installed" | grep -qxF "$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"; then
      echo "  = extension $ext"
    elif [ "$DRY" = 1 ]; then
      echo "  would install extension $ext"
    else
      code --install-extension "$ext" >/dev/null && echo "  + extension $ext"
    fi
  done
}

install_shell() {
  place shell/aliases.zsh "$CFG/shell/aliases.zsh"
  if ! grep -qs "shell/aliases.zsh" "$HOME/.zshrc"; then
    echo "  note: add to ~/.zshrc:"
    echo "    [ -f $CFG/shell/aliases.zsh ] && source $CFG/shell/aliases.zsh"
  fi
}

for t in "${TOOLS[@]}"; do
  case "$t" in
    ghostty | lazygit | yazi | nvim | zathura | vscode | shell)
      echo "==> $t"
      "install_$t"
      ;;
    *) echo "unknown tool: $t" >&2; exit 1 ;;
  esac
done
