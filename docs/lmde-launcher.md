# LMDE launcher shortcuts and power actions

Use Rofi's existing `drun` application search on LMDE Cinnamon and KRunner on
KDE, with the same Super+Space launcher shortcut. Keep the existing
`rofi-combi-menu` command supplied by dotfiles; do not install another launcher.

## Keyboard shortcut

The managed `manifests/desktop/cinnamon.dconf` snapshot contains only
`<Super>space` for the Rofi custom shortcut. The old Super+A and Alt+Space
bindings are intentionally excluded. Cinnamon's `switch-input-source` retains
`XF86Keyboard`; the backward layout shortcut, GNOME settings and Fcitx profile
are unchanged.

On a fresh LMDE restore, the existing desktop settings restore applies the
snapshot. On the current machine, edit **System Settings > Keyboard >
Shortcuts > Custom Shortcuts > rofi-combi-menu**: remove Super+A with Backspace
and keep Super+Space. If Alt+Space is present, remove it too. Do not restore the
entire desktop just to change this one binding.

On the ThinkPad where `custom0` was verified as `rofi-combi-menu`, the same
focused change can be made with dconf. On another machine, inspect the custom
shortcut IDs first; they can differ.

```bash
dconf read /org/cinnamon/desktop/keybindings/custom-keybindings/custom0/command
# Only if the command points to rofi-combi-menu:
dconf write /org/cinnamon/desktop/keybindings/custom-keybindings/custom0/binding "['<Super>space']"
./lm-desktop-settings.sh check-keybindings
```

This compares the whole managed keybindings subtree; unrelated local drift
may also be reported. Do not recapture the old launcher aliases into the
manifest. Verify Japanese input separately after changing the shortcut.

## Launcher actions

The native LMDE desktop restore installs five per-user `.desktop` entries.
To install or check only those entries, run as the desktop user:

```bash
./cinnamon/launcher-actions.sh --dry-run
./cinnamon/launcher-actions.sh
./cinnamon/launcher-actions.sh --check
```

| Search | Entry | Native command |
| --- | --- | --- |
| shutdown | Shut Down | `cinnamon-session-quit --power-off` |
| reboot | Restart | `cinnamon-session-quit --reboot` |
| logout | Log Out | `cinnamon-session-quit --logout` |
| lock | Lock Screen | `cinnamon-screensaver-command --lock` |
| suspend | Suspend | `systemctl suspend` |

The first three request Cinnamon's confirmation dialog (which may count down
automatically); lock and suspend act immediately. Save work before testing.
Search is harmless; selecting an entry may perform the action. No action is
executed during installation or tests.

Entries are installed under `${XDG_DATA_HOME:-$HOME/.local/share}/applications/`
with filenames `workstation-{shutdown,reboot,logout,lock,suspend}.desktop`.
The installer adopts byte-identical existing files, creates missing files,
and refuses conflicting files or symlinks without overwriting them. Review
and back up a conflicting entry before moving it aside and rerunning. The
check is read-only and exits nonzero for missing or conflicting entries.
No sudo or additional packages are required on an existing LMDE Cinnamon
installation. The installer is intended for that desktop; it does not install
Cinnamon or Rofi. KDE and macOS are not modified.

To undo the power entries, remove only the five files listed above after
reviewing their contents. The LMDE desktop restore will recreate them unless
its desktop section is skipped.

## Acceptance

On the ThinkPad, Rofi recognized the manually created shutdown entry and the
Super+Space binding was captured. The final single-binding state, Japanese
input, execution of all five power actions and a fresh desktop restore still
need real-machine verification. Tests exercise file installation, adoption,
conflicts, read-only checks and idempotency without invoking any power command.

Reference: [cinnamon-session-quit manual](https://manpages.debian.org/bookworm/cinnamon-session/cinnamon-session-quit.1.en.html).
