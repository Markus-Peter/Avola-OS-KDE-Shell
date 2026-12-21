# fastfetch – Avola's logo (Markus 2026-12-21)

`fastfetch` (PTLA-portal → System tools, Homebrew) shows Avola's **Doorway mark** in braille dots
(style B of the review): the outer arch in KDE's text colour, the inner door in KDE's accent.

- `share/fastfetch/config.jsonc` → `/etc/xdg/fastfetch/config.jsonc` (install.sh). fastfetch reads it for
  everyone who has no own `~/.config/fastfetch/config.jsonc`; an own config takes over completely.
- `bin/avola-fastfetch-logo` – run by fastfetch (`logo.type: command-raw`) every time: reads
  `kdeglobals` `[Colors:Selection] BackgroundNormal` (else `[General] AccentColor`) and
  `[Colors:Window] ForegroundNormal`, prints the mark in true colour; `--plain` / `NO_COLOR` without.
  The mark is 22 × 13 cells, generated from `branding/avola/avola-mark-*.svg` (Avola-OS-Themes).
- Keys and title in plain bold (one fixed colour is all fastfetch's config allows).
- `dev-install.sh` puts the config into `~/.config/fastfetch/` (only when there is none; `--remove` takes it out).
