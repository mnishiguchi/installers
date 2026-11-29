# Fedora Asahi final review

Date: 2026-11-29

Machine: 16-inch MacBook Pro (2021, M1 Pro), Fedora Asahi Remix 45 KDE
Wayland prerelease, aarch64, 16 KiB kernel pages.

## Verified on the configured workstation

- The default bootstrap and the optional `build,runtimes` sections passed
  their read-only checks, including the package manifests, existing dotfiles
  checkout, Fish login shell, and Mise tools and runtime selections.
- The selected Plasma settings, all eight live shortcut bindings, and the
  installed Compact Stats face and widget configuration passed `--check`.
- The standalone native ARM64 installation passed its 1Password layout and
  local version check (8.12.48).
- The installed Brave extension and settings files matched their policy
  manifests. Browser policy loading and extension behavior remain manual
  checks.

## Acceptance still pending

The live checks were run against the existing workstation. A fresh Fedora
restore, KDE apply and logout/login cycle, and a live signed 1Password
install or update remain untested. The
[workstation guide](../fedora-asahi.md) and
[desktop application guide](../fedora-asahi-applications.md) track remaining
hardware, application and development workflow checks.
