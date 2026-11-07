# Personal aliases & functions. Source from ~/.zshrc:
#   [ -f ~/.config/shell/aliases.zsh ] && source ~/.config/shell/aliases.zsh
# Needs: zoxide, yazi, lazygit (and op, jq, fzf for gpass)

alias lg='lazygit'

# zoxide as `cd`, auto-list directory contents after every cd
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init --cmd cd zsh)"
  cd() { __zoxide_z "$@" && ls; }
fi

# yazi wrapper: on quit, cd the shell into yazi's last directory
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# Copy a 1Password login's password to the clipboard.
# Usage: gpass <search>  (grep -i on title + email; fzf picks if multiple match)
gpass() {
  local matches item
  matches=$(op item list --format json 2>/dev/null |
    jq -r '.[] | [.id, .title, (.additional_information // "")] | @tsv' |
    grep -i -- $'\t'".*$*") || return 1
  if [[ $(wc -l <<<"$matches") -gt 1 ]]; then
    item=$(fzf --height=40% --reverse --delimiter='\t' --with-nth=2.. <<<"$matches") || return 1
  else
    item=$matches
  fi
  op item get "${item%%$'\t'*}" --reveal --fields label=password 2>/dev/null |
    tr -d '\n' | pbcopy
}
