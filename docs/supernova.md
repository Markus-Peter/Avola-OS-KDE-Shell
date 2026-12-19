# Supernova – the shell side (downloaded theme with colour presets)

Contract with the themes chat: project doc `claude/kde-shell-handover-supernova.md` (names, files,
switches). Design: `claude/gladsheim-colour-roles-spec.md`. Built 2026-12-15 (late evening) against
the contract; the theme files (`presets.json`, parts, colour-maker) come from `Markus-Peter/Avola-OS-Themes`,
branch `supernova` – **not there yet**, so everything here is tested with stand-ins only.

## Commands
| Command | What |
|---|---|
| `gladsheim-colours` | the engine: theme choice (KDE original / downloaded), presets (ours + own), dark/light, glow/shadow and transparency sliders, Unlock → pick → Lock (save as own preset / discard), palettes with own colours, delete own preset, themes folder. Calls the colour-maker and applies its output with KDE's own commands |
| `gladsheim-theme` | unchanged for KDE original; **while a downloaded theme is active** `list` / `set` / `status` go to `gladsheim-colours` – so the ◀ ▶ arrows and the swatches step through the theme's presets |
| `gladsheim-look` | does nothing while a downloaded theme is active (its parts are the theme's); "KDE original" runs `gladsheim-look look std1` = every part KDE's own again |
| `gladsheim-wallpaper theme` | uses the picture the colour-maker wrote for the current colours (`~/.local/state/gladsheim/theme-wallpaper`), else the image's |
| `gladsheim-sounds on/off/status` | KDE's own switch `kdeglobals [Sounds] Enable` (checked in knotifications: read and watched live) – the sound theme stays |
| `gladsheim-folder-icons on/off/status/scan` | the folder content script (`libexec/gladsheim-folder-icons`, user service `gladsheim-folder-icons.service`, **off by default**) |

## Files
- `~/.config/gladsheim/themes.conf` – `themes_dir=` (the folder in the home folder picked at the first download)
- `<themes_dir>/<theme>/presets.json` – the theme's presets (contract section 2)
- `<themes_dir>/<theme>/presets/<slug>.json` – own presets: `{id, name, from, <mode>: {s,t,l,a,w,e}}`; only the
  edited mode is stored, the other mode comes from the `from` preset
- `<themes_dir>/<theme>/palettes.json` – own palette colours per role
- `~/.local/state/gladsheim/colours.json` – theme, preset, mode, glow (−100…100, default 50),
  transparency (0…100, default 20 – the review page's value), the unlocked mix

## The colour-maker call (the interface the themes chat builds to)
```
python3 -I <colour_maker.py> --input <job.json> --out ~/.local/share
```
Found at `$GLADSHEIM_COLOUR_MAKER` (dev) or `/usr/share/gladsheim/colour-maker/colour_maker.py` (image).
`job.json`: `theme, preset, name, own, slug, from, mode, colours {s,t,l,a,w,e}, glow, transparency,
ids {colorscheme, aurorae, kvantum, plasma}` – the engine names the parts (contract section 4;
own mixes: `SupernovaOwn<Slug><Mode>`, `supernova-own-<slug>-<mode>`). The maker writes into
`--out` (`color-schemes/`, `aurorae/themes/`, `Kvantum/`, `plasma/desktoptheme/supernova/`,
`wallpapers/`) and prints **one JSON line** on stdout:
`{"colorscheme", "plasma", "aurorae", "kvantum", "wallpaper": "<absolute path>", "roles": {desktop, bar,
card, window, field, text, dim, border, hairline, accent, glow, onAccent, warning, error}}` – missing
keys = that part is skipped. `roles` feeds Firefox's colour file (`gladsheim-theme-apps`).

## Themes chat build (2026-12-15 23:45, themes `347badd`) – what changed
The colour-maker (`kde-themery/colour-maker/`, installed by the image to
`/usr/share/gladsheim/colour-maker/`) gets `theme_dir` in the job; it also writes the folder icons
(accent baked, named in the answer's `icons`), puts Kvantum into `~/.config/Kvantum/`, and returns
`wallpaper` = the right picture of the pre-made package `supernova-shockwave-<p>` if installed (no
SVG). Transparency default 20. The pre-made parts (pointers, wallpapers, sounds, boot/login) are
not released yet – they come with the signed download.

## Applied with KDE's own commands
colour scheme `plasma-apply-colorscheme`; Plasma style `plasma-apply-desktoptheme` (if it is
already active: `default` first, so KDE drops its cached SVGs after a slider move – check in the
VM); window border kwinrc Aurorae + KWin reconfigure; Kvantum `kvantummanager --set` + widgetStyle
(skipped if Kvantum isn't installed – **the clean image has no Kvantum**); pointer
`supernova-cursor-<from>-<mode>` if installed; folder icons `supernova-folders`; sounds
`supernova-pulse`; splash after login `supernova-afterlogin`. **Lock screen not switched** (a
broken lock screen locks you out – VM first). **Boot menu / boot splash / login per preset: not
yet** – they need the system route (admin password) from the downloaded files, which belongs with
the signed downloads.

## Each theme shows only its own controls (Markus 2026-12-15, 23:22)
"Theme specific controls should only be shown when the theme is selected and downloaded, also for
future themes." `gladsheim-colours status` → `controls` for the active theme; the panel shows a
section only if its name is listed:

| Theme | controls |
|---|---|
| KDE original (always) | `mode` (Dark/Light), `windows` (windows in the theme colour) |
| Runes (only if its pack is installed) | `palettes`, `mode`, `look` (Breeze/Smooth/Runes per part), `text` (text colour), `windows`, `bootLogin` |
| a downloaded preset theme (default) | `presets`, `mode`, `glow`, `transparency`, `unlock` |
| … or its own list | `<themes_dir>/<theme>/theme.json` → `{"controls": [...]}` (unknown names ignored) |

Always shown, not tied to a theme: Theme choice, Sounds and folders, Desktop layout, Background.
With KDE original the Runes palettes are not offered (Breeze only); `gladsheim-look` and the
palette engine run only for KDE original and Runes.

## Settings panel
"Theme" box: KDE original / Supernova, Glow (Shadow · Flat · Glow) and See-through sliders,
Unlock colours → Surfaces / Text / Lines / Accent / Status (Warning, Error) → palette + "+" (own
colour, kept) → Lock → "Save as a new preset?" Yes (name + Save) / No (discard) / Keep editing;
Delete preset for own ones. "Sounds and folders" box: the two switches. The per-part "Look" box
hides while a downloaded theme is active.

## Not yet / to check
- Downloads (signed index, folder choice at the first download) – separate step; for testing,
  put an unpacked theme in `<themes_dir>/supernova/` and run `gladsheim-colours themes-dir <dir>`.
- VM: the Plasma style reload after a slider move, Kvantum, the cursor, `custom-icon-name` in
  Nautilus, the sounds switch.

## GTK apps (Nautilus) – VM 2026-12-17
GTK/libadwaita apps read neither `kdeglobals` nor KDE colour schemes, and KDE's own GTK sync
doesn't run for themes set from a script. Nautilus kept Breeze folders and KDE's default grey/blue.
Now, for every apply:
- **Colours:** `gtk_colours()` turns the applied `.colors` scheme into libadwaita's named colours
  (`@define-color window_bg_color …`) **and** CSS variables (`--window-bg-color`, libadwaita 1.6+),
  written as the same marked block gladsheim-theme uses at the end of `gtk-4.0/gtk.css` and
  `gtk-3.0/gtk.css` (the user's own lines and KDE's `@import "colors.css"` stay); plus
  `gsettings … color-scheme` for dark/light and the Flatpak read access. Mapping: Window → window,
  sidebar; View → view; Header → headerbar; Button → card, dialog, thumbnail; Tooltip → popover;
  Selection → accent; View Negative/Positive/Neutral → destructive+error / success / warning.
- **Icons:** `gtk_icons()` sets `org.gnome.desktop.interface icon-theme` and
  `gtk-icon-theme-name` in `gtk-3.0`/`gtk-4.0` `settings.ini` (also in gladsheim-look for KDE/Runes).
- Existing setups get it with the next theme apply (pick a preset again, or `gladsheim-colours apply`);
  open Nautilus windows may need a restart.

## Twin names (VM 2026-12-17)
KDE ignores `plasma-apply-colorscheme <name>` when `<name>` is already active ("already set as the
theme for the current Plasma session"). In an unlocked mix every pick after the first one, and
every glow / see-through move, rewrote the files under the same name – and nothing changed on
screen. Now, when the name would repeat, `make()` gives the colour scheme, window border and Kvantum
theme a twin name (`…B`, `…-b`); the next apply flips back, and the unused twin's files are removed.

## Pointers in ~/.icons (VM 2026-12-17)
KDE's pointer list (`plasma-apply-cursortheme --list-themes`) does not search
`~/.local/share/icons` while `XCURSOR_PATH` is empty – the 34 Supernova pointers were installed but
invisible, the pointer stayed Breeze. `gladsheim-themes` now installs pointers into `~/.icons`, where
KDE's own "Get New Cursors" puts them (KDE first – no XCURSOR_PATH script). Pointers from older
installs are linked into `~/.icons` the next time a preset is applied; remove cleans both places.

## Surface swatches (contract section 10, 2026-12-17)
A swatch normally shows the preset's accent. Presets named after their **surface** (Black, Dark
grey, Grey) showed only their accent – a red dot for Black. `presets.json` may mark them
`"swatch": "surface"`; until a release carries the key, `"group": "neutral"` counts as that. Own
presets take their `from` preset's kind. `gladsheim-colours accents` then prints
`<id> <accent> surface <s> <l> <a>` (dark-mode colours, whatever the mode), and the Settings panel
draws the surface with a thin ring in the line colour and a small accent heart.

## Wallpaper = the whole package (themes handover 2026-12-16, Supernova 2026.12.2)
Each `supernova-shockwave-<p>` package has six pictures per mode, one per screen shape (16:9 at two
sizes, 16:10, 21:9, 32:9, portrait). `gladsheim-colours` sets the **package folder** as the wallpaper
(the colour-maker's `wallpaper_package`, or worked out from `wallpaper` with older colour-makers),
so Plasma picks the closest picture per screen and `images_dark/` for a dark scheme – the way
KDE's own default wallpaper is set. Before, one picture chosen by name could be the 32:9 one.

## Themes that come with the image (2026-12-19, claude/avola-startup-and-logo.md §10)
- The image puts a theme unpacked like a download into **`/usr/share/gladsheim/kits/<id>/`**
  (`theme-package.json`, `presets.json`, `theme.json`, `parts/`…) and its parts (pointers,
  wallpapers, sounds) into `/usr/share/icons|wallpapers|sounds`. A link **`kits/default` → `<id>`**
  makes it the theme of new users (no `colours.json` yet); without it KDE original.
- It counts as installed: in the theme list, its `controls` sliders show, presets and Unlock/Lock
  work; own presets go to `~/.local/share/gladsheim/themes/<id>/presets/` when no themes folder was
  chosen. "Get themes" shows it as "Comes with Avola OS", without a remove button. A downloaded
  newer version in the themes folder wins; removing that brings the image's copy back.
- **Login only** (§1–2): "Use <preset>" installs only the theme's login (`parts/sddm/`); the boot
  menu and splash are always the image's Avola ones. Feature `login` (or the old `boot-login`).
