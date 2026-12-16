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

## Boot menu and login (Markus 2026-12-16: separate from the colours)
Changing presets or themes never asks for a password. Settings → Theme shows **"Use <preset>"**
and **"Image's own"** for themes with the feature `boot-login` (a signed file only – test themes
can't): `gladsheim-colours boot-login [reset]` → `pkexec /usr/libexec/gladsheim-theme-system
apply <themes dir>/<id>/versions/<v>.gtheme.tar.gz <preset>` (own presets: their `from`).
The helper (root, admin password every time) copies the theme FILE away from the user, checks its
signature with the image's key, extracts only `parts/grub/<id>-grub-<preset>/` and
`parts/sddm/<id>-login-<preset>/` (regular files, safe names, each against FILES.sha256) into
`/var/lib/gladsheim/themes/<id>/grub/…` and `/var/lib/gladsheim/sddm-themes/…` (SELinux: labelled
like `/usr/share/sddm/themes`, set in the image's 55-login.sh; `restorecon` after copying), writes
`boot-theme=` / `login-theme=` into `/etc/gladsheim/system-look.conf`, runs
`gladsheim-grub-sync` (boot menu now in /boot; it accepts `boot-theme` only under
`/var/lib/gladsheim/themes/`), and points SDDM there
(`/etc/sddm.conf.d/90-gladsheim-theme-login.conf`; a `Current=` in `/etc/sddm.conf` is put aside and
restored by `reset`). `gladsheim-themes` keeps the signed file + `.sig` in `versions/` for this.
The boot splash (Plymouth) stays the image's.

## Not yet
- Extras (optional downloads) – none exist yet.
- The public key is in the image (`/usr/share/gladsheim/keys/allowed_signers`, Markus's key of
  2026-12-16); downloads work once the themes chat publishes the list.
- Tested here with a signed format-2 test file from a local server: install, update (own presets
  kept, two versions kept), tampered checksum, link out of its folder, wrong key, edited list,
  unknown kind, test-switch file, remove (with and without presets). Not tried in Plasma yet.
