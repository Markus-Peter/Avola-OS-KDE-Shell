# Theme downloads (format 2)

Contract: project doc `claude/theme-downloads-handover.md` (themes chat). Built 2026-12-16 (night).

## `bin/gladsheim-themes`
| Command | What |
|---|---|
| `list [--refresh]` | the theme list (JSON) merged with what is installed: state `download` / `installed` / `update` / `needs-update` (+ why), preview card cached in `~/.cache/gladsheim/themes/`, folder, test switch |
| `install <id>` | download + install or update |
| `install-file <file>` | only with the test switch on: a theme file from disk; unsigned is allowed and marked (`<id>/UNSIGNED`) |
| `remove <id> [--drop-presets]` | switches to KDE original first if active; removes parts, versions and what the colour-maker wrote; own presets stay unless asked |
| `test on/off/status` | the test switch (off by default, `themes.conf` `test_themes=`) |
| `folder [<dir>]` | the themes folder (inside the home folder; asked at the first download) |

**Check order** (as the contract): signature of `index.json` (`ssh-keygen -Y verify`, namespace
`gladsheim-theme`, identity `themes@gladsheim`, `/usr/share/gladsheim/keys/allowed_signers`) →
signature of the file → its sha256 from the list → safe unpack (one top folder = the id; no
absolute paths, no `..`, only files/folders/links, links stay in their folder; Python
`filter="data"`) → `FILES.sha256` (every file listed and right, nothing extra, no program files) →
`format` 2, `kind` known (`style-kit`), `requires_features` known, `requires` (engine 1, Plasma,
colour-maker version from `/usr/share/gladsheim/colour-maker/themekit/__init__.py`) → install.
The list is cached ~1 h; offline or unchecked → the last checked list + an error line.

**Folders:** `<themes dir>/<id>/versions/<version>/`, `current -> versions/<version>`, the current
+ one older version kept; `presets/` and `palettes.json` = the user's, never touched by updates;
`installed.json` = what went where. Parts: `parts/cursors` → `~/.local/share/icons`,
`parts/wallpapers` → `~/.local/share/wallpapers`, `parts/sounds` → `~/.local/share/sounds`,
`parts/lock`, `parts/splash` → `kpackagetool6 --type Plasma/LookAndFeel` (installed; the lock
screen is still not *switched on* until its VM check). **Boot menu / login (`system_parts`) are not
installed yet** – they need the admin-password route (`/var/lib/gladsheim/themes/<id>/`); then
Supernova's `controls` can add `bootLogin`.

`gladsheim-colours` reads an installed theme from `<id>/current/` (presets, `theme-package.json`
→ `controls`) and passes `theme_dir = <id>/current` to the colour-maker.

## Settings → "Get themes"
One row per theme: preview card, name + version (→ new version), description + size or the
reason it needs a system update / "Unsigned test theme"; Download / Update, "Installed", remove
(asks: Remove – keeps own presets / Also my presets / Cancel). Folder line with a folder button,
refresh button, **Test themes** switch → "Install a theme file…". The first download asks for
the folder (KDE's folder dialog).

## Not yet
- The public key: `allowed_signers` goes into the image once Markus has made the key pair
  (until then the list can't be checked and nothing installs, except test files).
- Extras (optional downloads) – none exist yet; system parts (boot menu, login).
- Tested here with a signed format-2 test file from a local server: install, update (own presets
  kept, two versions kept), tampered checksum, link out of its folder, wrong key, edited list,
  unknown kind, test-switch file, remove (with and without presets). Not tried in Plasma yet.
