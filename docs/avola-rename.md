# The Avola rename (Markus 2026-12-19: "change everything to Avola")

The KDE edition was called Gladsheim. Since this change the shell uses Avola names everywhere:

| Before | Now |
|---|---|
| `gladsheim-*` commands, `/usr/libexec/gladsheim-*` | `avola-*` |
| widgets `org.gladsheim.*`, wallpaper `org.gladsheim.desktop` | `org.avola.*`, `org.avola.desktop` |
| Gladsheim Center / Meters / Terminal Table / Boot Table / Desktop | Avola Center / Meters / Terminal Table / Boot Table / Desktop |
| Plasma style `gladsheim` | `avola` |
| `~/.local/state/gladsheim`, `~/.local/share/gladsheim`, `~/.config/gladsheim`, `~/.cache/gladsheim` | `…/avola` |
| `/usr/share/gladsheim/layouts` | `/usr/share/avola/layouts` |
| user services `gladsheim-*.service/.path` | `avola-*` |
| Konsole profile `Gladsheim` | `Avola` (the image ships `/usr/share/konsole/Avola.profile`) |

## Transition (remove once everything has switched)

- **Old command names** are stand-ins written by `install.sh`. Each one logs a line (tag
  `avola-old-name`) and runs the new command. Check: `journalctl -t avola-old-name`. If it
  stays empty, delete the "Old names" block in `install.sh`.
- **Home folders** are taken over once at login, before Plasma starts:
  `/etc/xdg/plasma-workspace/env/avola-rename.sh` → `libexec/avola-rename-migrate`. It moves
  the folders (the old name stays as a link) and renames the widgets in the panel config, so
  panels and widget settings stay. It keeps `*.before-avola` copies of the files it edits, logs
  with the tag `avola-rename`, and writes `~/.local/state/avola/renamed.done`.
  Run it again by hand: log out, then from a text console run `avola-rename-migrate --force`.
- **Owned by the image (build chat), accepted in both forms until it switches:**
  - `/var/lib/avola` + `/etc/avola` are used once `/var/lib/avola` exists. Until then the
    helpers use `/var/lib/gladsheim` + `/etc/gladsheim`.
  - `avola-grub-sync` is used, or `gladsheim-grub-sync` while only that one exists.
  - The theme key is read from `/usr/share/avola/keys/allowed_signers` or `/usr/share/gladsheim/keys/…`.
  - System kits are read from `/usr/share/avola/kits` or `/usr/share/gladsheim/kits`.
- **Theme signatures (themes chat):** the namespace `avola-theme` or `gladsheim-theme` is
  accepted, with the identity `themes@avola` or `themes@gladsheim`.
- Firefox: the old "Gladsheim theme" block is removed when the new one is written. VS Code:
  the old extension `gladsheim.gladsheim-theme` is uninstalled, and a `"Gladsheim"`
  colour-theme setting follows the new name.

Palette slug: the wallpaper's palette list and its test now name the default palette `avola`
(formerly `gladsheim`). The colour palettes are out of the image for now. When they come back,
the themes repo must use the same slug (`avola-dark.env`, `glow-avola.png`).
