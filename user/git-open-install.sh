#!/usr/bin/env bash
# Install git-open from its upstream repository without replacing existing files.
set -euo pipefail
repo="$HOME/.local/opt/git-open"
command_path="$HOME/.local/bin/git-open"
url=https://github.com/paulirish/git-open.git

if [[ -e "$command_path" || -L "$command_path" ]]; then
  if [[ -L "$command_path" && "$(readlink "$command_path")" == "$repo/git-open" && -x "$command_path" ]]; then
    printf 'Already installed: %s\n' "$command_path"
    exit 0
  fi
  printf 'Refusing to replace existing %s\n' "$command_path" >&2
  exit 1
fi
if [[ -e "$repo" || -L "$repo" ]]; then
  printf 'Refusing to replace existing %s\n' "$repo" >&2
  exit 1
fi
mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
git clone -- "$url" "$repo"
[[ -x "$repo/git-open" ]] || { printf 'Upstream command is not executable\n' >&2; exit 1; }
ln -s "$repo/git-open" "$command_path"
printf 'Installed %s\n' "$command_path"
