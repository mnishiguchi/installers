# LMDE launcher consistency

- The ThinkPad's existing Rofi `drun` search recognized a manually created
  Shut Down desktop entry; the five power actions were configured manually.
  Actual invocation of all five actions has not been verified.
- Cinnamon's shortcut dialog reassigned Super+Space from forward keyboard
  layout switching to Rofi. The captured `switch-input-source` value retains
  `XF86Keyboard`; leave the GNOME schema and backward binding untouched.
- Manage only Super+Space for Rofi, removing the legacy Super+A and Alt+Space
  bindings from the snapshot. Match the captured custom list and Rofi name;
  the command, Flameshot, CopyQ, terminal and other settings remain unchanged.
- Store five desktop entry templates and install them through the LMDE desktop
  bootstrap or a focused standalone helper. Adopt exact existing entries,
  refuse conflicts and symlinks, and never invoke power actions at install time.
- Pending: live single-binding acceptance, Japanese input verification,
  actual power action behavior and fresh LMDE desktop restore.
