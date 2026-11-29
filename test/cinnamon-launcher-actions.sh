#!/usr/bin/env bash
set -Eeuo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
script="$repo/cinnamon/launcher-actions.sh"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
export HOME="$scratch/home" XDG_DATA_HOME="$scratch/xdg"
mkdir -p "$HOME"
applications="$XDG_DATA_HOME/applications"
source_dir="$repo/manifests/desktop/launcher-actions"

expect_failure() {
  if "$@"; then
    echo "unexpected success: $*" >&2
    exit 1
  fi
}

# Guard against running the installer with elevated privileges.
if [[ $EUID == 0 ]]; then
  expect_failure bash "$script" --check
  printf '%s\n' 'cinnamon-launcher-actions: root guard ok; run remaining tests as a normal user'
  exit 0
fi

expect_failure bash "$script" --check
bash "$script" --dry-run
[[ ! -e "$XDG_DATA_HOME" ]]
mkdir -p "$applications"
printf '%s\n' 'keep unrelated desktop entry' > "$applications/other.desktop"
# Conflict preflight must not install any of the other missing entries.
printf '%s\n' 'unrelated existing shutdown' > "$applications/workstation-shutdown.desktop"
expect_failure bash "$script"
[[ $(cat "$applications/workstation-shutdown.desktop") == 'unrelated existing shutdown' ]]
[[ ! -e "$applications/workstation-reboot.desktop" ]]
rm -- "$applications/workstation-shutdown.desktop"
ln -s "$scratch/absent" "$applications/workstation-shutdown.desktop"
expect_failure bash "$script"
[[ -L "$applications/workstation-shutdown.desktop" && ! -e "$scratch/absent" ]]
rm -- "$applications/workstation-shutdown.desktop"

# Adopt a matching manually installed entry and create only missing ones.
cp -p -- "$source_dir/workstation-shutdown.desktop" "$applications/"
touch -t 200001010000 "$applications/workstation-shutdown.desktop"
before=$(stat -c '%i:%Y' "$applications/workstation-shutdown.desktop")
bash "$script"
bash "$script" --check
[[ $(stat -c '%i:%Y' "$applications/workstation-shutdown.desktop") == "$before" ]]
for source in "$source_dir"/*.desktop; do
  cmp -- "$source" "$applications/${source##*/}"
done
# Validate the intended commands without executing them.
grep -Fx 'Exec=cinnamon-session-quit --power-off' "$applications/workstation-shutdown.desktop"
grep -Fx 'Exec=cinnamon-session-quit --reboot' "$applications/workstation-reboot.desktop"
grep -Fx 'Exec=cinnamon-session-quit --logout' "$applications/workstation-logout.desktop"
grep -Fx 'Exec=cinnamon-screensaver-command --lock' "$applications/workstation-lock.desktop"
grep -Fx 'Exec=systemctl suspend' "$applications/workstation-suspend.desktop"
before=$(stat -c '%i:%Y' "$applications"/workstation-*.desktop)
bash "$script"
[[ $(stat -c '%i:%Y' "$applications"/workstation-*.desktop) == "$before" ]]
[[ $(cat "$applications/other.desktop") == 'keep unrelated desktop entry' ]]
# Check drift without repairing a modified file.
printf '%s\n' 'changed' >> "$applications/workstation-lock.desktop"
expect_failure bash "$script" --check
expect_failure bash "$script"
grep -Fx changed "$applications/workstation-lock.desktop"
# Exercise default XDG path independently.
env -u XDG_DATA_HOME bash "$script"
env -u XDG_DATA_HOME bash "$script" --check
[[ -f "$HOME/.local/share/applications/workstation-suspend.desktop" ]]
printf '%s\n' 'cinnamon-launcher-actions: ok'
