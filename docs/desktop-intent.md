# The Gladsheim desktop – what it should look like (for Claude CLI in the VM)

Written 2026-12-16 by the "KDE shell extension" chat (claude.ai) for Claude CLI running in Markus's
VM. Markus: "there are many of my applets not visible in the VM – Claude CLI should know everything
about the build intention". This is the whole intention in one place; the details per piece are in
the other files of `docs/` (named below). Image: `ghcr.io/markus-peter/avola-os-kde-tuxedo-dx:dev`,
45.20261216 or later, pins this repo (`KDE_SHELL_COMMIT` in the Gladsheim repo's
`build_files/versions.env`).

## 0. Most likely reason the applets are missing – check this first

The panels are built **only once, at the first login** (`/usr/libexec/gladsheim-first-look`, marker
`~/.local/state/gladsheim/first-look.done`). A user that existed before the applets were added keeps
the **old panels** – the widgets are installed in the image but nobody put them on a panel.

1. `ls /usr/share/plasma/plasmoids/ | grep gladsheim` → must list `org.gladsheim.center`,
   `org.gladsheim.settings`, `org.gladsheim.meters`, `org.gladsheim.boottable`,
   `org.gladsheim.terminaltable`. If one is missing, the image is older than expected.
2. `ls ~/.local/share/plasma/plasmoids/ ~/.local/bin/gladsheim-* 2>/dev/null` and
   `cat ~/.local/state/gladsheim/dev-install.files 2>/dev/null` → copies from an old
   `./dev-install.sh` **shadow the image's newer versions**. Remove them with
   `./dev-install.sh --remove` (from a clone of this repo) or delete the listed files.
3. **Rebuild the panels:** `gladsheim-layout top` (or `bottom`). It saves the old panels to
   `~/.local/state/gladsheim/panels-<date>.appletsrc` first, then runs the layout script through
   Plasma (`org.kde.PlasmaShell.evaluateScript`). Plasma restarts its panels.
4. Errors: `journalctl --user -b | grep -iE 'gladsheim|qml|plasmashell' | tail -50`.
5. Still missing one widget? The layout adds a widget only if Plasma knows it
   (`knownWidgetTypes` in `share/layouts/*.js`) – a QML error in the widget makes it unknown.
   `plasmoidviewer` is not in the image; the journal of step 4 shows the QML error. A widget that
   is placed but draws nothing: a button-only widget must use `fullRepresentation` (Plasma 6.8
   creates no item for compact-only widgets – found in the VM 2026-12-16).

Please report what you find in `docs/vm-findings.md` in this repo (create it), with the image
version (`gladsheim-channel status`) – the shell chat reads it. Fix small things, but **push only
after Markus's OK** (his rule for every repo), and never while an image build runs.

## 1. The rules behind everything

- **KDE first** (Markus's most important rule): if a KDE setting can do it, the applet only switches
  that KDE setting – never replaces it. Our own code only where KDE has nothing.
- **Clean KDE image:** the image has only KDE's own look (Breeze / Breeze Dark, Ocean sounds, Breeze
  login), plus the shell and the applets. Every other theme (Supernova first) is a **download** from
  Settings. The dock-icon **halo** stays (Plasma style `gladsheim` = Breeze + `widgets/tasks.svg`).
- **Admin password every time** for anything system-wide (pkexec, `auth_admin`, nothing remembered).
- A theme's own controls show **only while that theme is selected**.

## 2. The two layouts (`gladsheim-layout top|bottom`, default top)

### Top layout ("GNOME style", default)
```
TOP BAR (full width, floating):
[Kickoff] [Pager 1 2 3 4] [Avola menu]   ……   [23:34 · Tue 15 Dec]   [System meters] [Weather] [Terminal table]  ‖  (Tray pill panel)
Avola menu = [images] | [log out][restart][shut down] | [Avola settings] | [do not disturb][caffeine][tiling]  (2026-12-19)
                                   Gladsheim Settings   Gladsheim Center (exactly centred)   KDE weather + ours

BOTTOM (three separate small floating panels, same hiding as the dock):
                                     [ Dock: pinned + running apps (icon task manager) ]
                                      centre, grows outward, halo on running apps
(the meters moved into the top bar 2026-12-17; the image switcher into the Avola menu 2026-12-19)
```
### Bottom layout ("KDE style")
```
SLIM TOP BAR (hides until the top edge is touched):  ……  [◀ Settings ▶]  ……  [Center]  ……  [Weather] [Terminal table]  ……
BOTTOM PANEL:  [Kickoff] [Pager] [Boot table] [  task bar …  ] | [System meters] | [Tray] [Show desktop]
```
Visibility of the bar and of the dock/corner bars: Settings → Desktop layout (Always / Hide if
covered / Hidden), dock size there too (`gladsheim-dock`).

## 3. The applets (Plasma 6 widgets in `plasmoid/`)

| Widget | Where | What you see | Click / open | Doc |
|---|---|---|---|---|
| **Gladsheim Center** `org.gladsheim.center` | top bar, exact centre | caffeine cup · time + date pill · tiling icon | hover the pill → card: do not disturb, calendar, world clock (up to 4 places), media player, reminder, log out / restart / shut down | `center-widget.md` |
| **Gladsheim Settings** `org.gladsheim.settings` | top bar, left of the Center | ◀ Settings ▶ pill (arrows step the theme's colour presets) | panel on the left half: Theme (KDE original / downloaded), Get themes, Theme colour + Dark/Light, Sounds and folders, Windows (KDE original), Desktop layout, Background; theme-specific controls only for that theme | `settings-widget.md`, `supernova.md`, `theme-downloads.md` |
| **Terminal table** `org.gladsheim.terminaltable` | top bar, right of the Center (swapped with the meters 2026-12-15) | Terminal + Claude buttons (+ local AI with LM Studio) | KDE's **Yakuake** drops down on the right half; Claude = always a new tab; hides on focus loss | `terminal-table.md` |
| **System meters** `org.gladsheim.meters` | top bar, right of the clock (bottom layout: before the tray) | CPU · GPU · RAM · temps · disk · net | panel with graphs; "Details" → KDE System Monitor | `meters-widget.md` |
| **Boot table** `org.gladsheim.boottable` | bottom-left corner (bottom layout: after the workspaces) | one button, a dot when a newer image is ready | opens the **Bootc Image Switcher** (Linux-Apps) on the left half | `boot-table.md` |
| KDE **Weather** `org.kde.plasma.weather` | top bar, right of the centre | KDE's own | place set in its own settings | – |

Packages the applets need in the image (all checked by the image build): Yakuake, Kvantum,
kdeplasma-addons (weather, picture of the day), libksysguard + ksystemstats (meters), Kröhnkite
(tiling), the Bootc Image Switcher (`/usr/bin/bootc-image-switcher`), the colour-maker
(`/usr/share/gladsheim/colour-maker/`), the theme key (`/usr/share/gladsheim/keys/allowed_signers`).

## 4. Themes – how it should behave

- **KDE original** (default): Breeze; Settings shows only Dark/Light and "Windows in theme colour".
  The ◀ ▶ arrows stay but have nothing to step through.
- **Settings → Get themes:** the signed list from `Markus-Peter/Avola-OS-Themes` (release `theme-index`).
  Supernova 2026.12.1 is online. Download asks once for a themes folder in the home folder.
  Everything is checked (signature with the image's key, sha256, safe unpack, every file's
  checksum). Test switch (off by default) allows an unsigned file.
- **Supernova selected:** 17 colour presets (◀ ▶ and swatches), Dark/Light, Glow (shadow ↔ glow)
  and See-through sliders, Unlock colours → own preset → Lock (save / discard). The colour-maker
  writes colour scheme, Plasma style, window border, Kvantum style and folder icons; pointer,
  wallpaper per preset, sounds come from the download.
- **Boot menu and login** of a theme: **separate** from the colours (Markus 2026-12-16). Settings →
  Theme → **"Use <preset>"** asks for the admin password once; "Image's own" goes back. Changing
  presets never asks. The boot splash (Plymouth) always stays the image's.
- Commands: `gladsheim-colours`, `gladsheim-themes`, `gladsheim-theme`, `gladsheim-look`,
  `gladsheim-sounds`, `gladsheim-folder-icons`, `gladsheim-wallpaper` – all print help without
  arguments.

## 5. What to check in the VM (and report in `docs/vm-findings.md`)

1. After `gladsheim-layout top`: every widget of section 2 at its place; the clock exactly centred;
   dock + both corner panels hide together. Then `gladsheim-layout bottom` and back.
2. Center: card opens on hover; caffeine/tiling icons switch; world clock "Add a place".
3. Settings: compact panel; Get themes → Download Supernova → presets, sliders, Unlock/Lock;
   "Use <preset>" (password) → reboot → boot menu + login in that preset; "Image's own" back.
4. Terminal table: Yakuake on the right half under the button; Claude opens a new tab; the
   Terminal button toggles; clicking the button while open doesn't close-and-reopen it.
5. Boot table: the switcher opens on the left half; the password dialog names the action.
6. Meters: values (VM has no real GPU – GPU values may be empty).
7. Known VM limits: no 3D acceleration (blur/glow may be missing), temperatures read 0.
