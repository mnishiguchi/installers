#!/usr/bin/env bash
# Install the shared launcher power actions using native Cinnamon commands.
set -Eeuo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source_dir="$repo/manifests/desktop/launcher-actions"
applications="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
readonly -a actions=(shutdown reboot logout lock suspend)
mode=install

usage() {
  cat <<'HELP'
Usage: cinnamon/launcher-actions.sh [--check | --dry-run]
Install five per-user Cinnamon launcher entries. Existing matching files are
adopted unchanged; differing files or symlinks are refused. No power action
is executed by this script. Run as the normal desktop user, not with sudo.
HELP
}

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

case "${1:-}" in
  --help|-h) usage; exit 0 ;;
  --check) mode=check ;;
  --dry-run) mode=preview ;;
  '') ;;
  *) usage >&2; exit 1 ;;
esac
(( $# <= 1 )) || fail 'expected at most one option'
[[ $EUID -ne 0 ]] || fail 'run as the desktop user, not root'
[[ $(uname -s) == Linux ]] || fail 'requires Linux and Cinnamon'

# Inspect every destination before creating anything. Never replace an
# unrelated application entry, even when only one of the five conflicts.
pending=()
conflict=0
for action in "${actions[@]}"; do
  name="workstation-$action.desktop"
  source="$source_dir/$name"
  destination="$applications/$name"
  [[ -f "$source" ]] || fail "missing manifest: $source"
  if [[ -L "$destination" ]]; then
    printf '  [conflict] symlink: %s\n' "$destination" >&2
    conflict=1
  elif [[ -e "$destination" ]]; then
    if [[ -f "$destination" ]] && cmp -s -- "$source" "$destination"; then
      printf '  [ok] %s\n' "$name"
    else
      printf '  [conflict] existing file differs: %s\n' "$destination" >&2
      conflict=1
    fi
  else
    pending+=("$name")
    printf '  [review] missing: %s\n' "$destination"
  fi
done
(( conflict == 0 )) || fail 'review conflicting entries; no files changed'

case "$mode" in
  check) (( ${#pending[@]} == 0 )); exit ;;
  preview) exit 0 ;;
esac
(( ${#pending[@]} > 0 )) || exit 0

mkdir -p -- "$applications"
# Publish each new file without clobbering a destination created since preflight.
# Stage in the same directory to make the hard-link publication atomic.
temporary=''
trap 'if [[ -n "$temporary" ]]; then rm -f -- "$temporary"; fi' EXIT
for name in "${pending[@]}"; do
  temporary=$(mktemp "$applications/.workstation-launcher.XXXXXX")
  install -m 0644 -- "$source_dir/$name" "$temporary"
  ln -T -- "$temporary" "$applications/$name" || fail "could not create $name without overwriting; rerun after review"
  rm -f -- "$temporary"
  temporary=''
  printf '  [ok] installed %s\n' "$name"
done
