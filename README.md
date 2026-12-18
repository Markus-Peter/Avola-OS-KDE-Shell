# Avola OS KDE shell

The KDE-specific part of **Avola OS Gladsheim** (the KDE edition of Avola OS – "A Vault Of Lovely
Apps"): panel layouts, widgets, switches and the theme commands. The colours themselves come from
the [Avola-OS-Themes](https://github.com/Markus-Peter/Avola-OS-Themes) repo. The
[Avola-OS-KDE](https://github.com/Markus-Peter/Avola-OS-KDE) image installs a pinned commit of
this repo.

## Commands

| Command | What |
|---|---|
| `gladsheim-theme list` | all themes: Gladsheim (blue, default), Ember, Moss, Glacier, Blood Moon, Copper, Aurora – dark + light |
| `gladsheim-theme set <theme> [dark\|light]` | applies it to Plasma, KDE/Qt apps, GTK apps (Nautilus …), Flatpaks, Konsole |
| `gladsheim-layout top` | top bar (launcher, workspaces, clock, tray) + floating dock – default |
| `gladsheim-layout bottom` | classic KDE panel at the bottom |
| `gladsheim-buttons right\|left` | window buttons right (Windows) or left (Mac) |
| `gladsheim-caffeine on\|off\|toggle\|status` | keep the screen on (no dimming, lock or sleep) |
| `gladsheim-tiling on\|off\|toggle\|status` | automatic tiling (Kröhnkite) on or off, for all workspaces |
| `gladsheim-dock size <px\|default>`, `gladsheim-dock behaviour always\|covered\|hidden` | dock size and when it hides (bottom panel in the "bottom" layout) |
| `gladsheim-remind 25 "text"` | notification in 25 minutes (`list`, `cancel <id\|all>`) |
| `gladsheim-power off\|reboot\|logout` | shut down / restart / log out **at once** – no waiting for every window to close (the Center's power buttons) |

## Gladsheim Center

The clock in the middle of the top bar is the **Gladsheim Center** widget.
Hover it and a wide card drops down: calendar, quick toggles as round icons
(caffeine, do not disturb, tiling, top/bottom layout, buttons left/right), a theme rotator
(◀ name ▶, dark/light), a small reminder, dock settings (size, always shown / hide when
covered / always hidden) and CPU / memory / temperature. Details: [docs/center-widget.md](docs/center-widget.md).

At the first Plasma login each user gets the default theme, the `top` layout
and 4 workspaces (`gladsheim-first-look`, once; log in
`~/.local/state/gladsheim/first-look.log`).

## Layout

| Path | Installed to |
|---|---|
| `bin/` | `/usr/bin` |
| `libexec/` | `/usr/libexec` |
| `share/layouts/*.js` | `/usr/share/gladsheim/layouts` (Plasma desktop scripts) |
| `share/autostart/` | `/etc/xdg/autostart` |
| `plasmoid/<id>/` | `/usr/share/plasma/plasmoids/<id>` (Plasma widgets) |
| `wallpaper/<id>/` | `/usr/share/plasma/wallpapers/<id>` (Plasma wallpapers) |

`./install.sh <root>` installs everything. The themes are expected in
`/usr/share/gladsheim/themes` (the themes repo's `dist/`).

The planned desktop – two layouts and five own extensions, KDE settings first – is
specified in [docs/desktop-layout.md](docs/desktop-layout.md). The wallpaper plugin
Gladsheim Desktop (v0.1) is described in [docs/desktop-wallpaper.md](docs/desktop-wallpaper.md);
its logic tests run without Plasma: `node tests/desktop-logic-test.js`.

To try changes on a running Gladsheim without building an image:
`./dev-install.sh` (into your home folder; `--remove` undoes it).

## Start-up splash

After login, before the desktop appears, Plasma shows a splash. Gladsheim's
is `lookandfeel/org.gladsheim.splash` (a Look-and-Feel package with only a
splash): the Yggdrasil logo in the theme's accent colour on its background,
fading in, breathing gently while Plasma loads, fading out. Colours come from
the user's colour scheme, so it follows `gladsheim-theme`. Default for every
user via `/etc/xdg/ksplashrc` (a choice in System Settings → Colours & Themes →
Splash Screen wins). Try it: `ksplashqml org.gladsheim.splash --test`.
It replaces KDE's Breeze splash (allowed – KDE's trademark rules only limit
*using* their logo, not removing it).

## Planned

Rounded window corners and a gradient border, Gladsheim icons; more for the
Center card (see docs/center-widget.md).

## Copied links → JDownloader

KWin shows the clipboard to X11 apps (JDownloader runs under XWayland) only
while they have focus, so JDownloader's own clipboard monitoring misses links
copied elsewhere – on GNOME it doesn't. `gladsheim-clip-to-jdownloader` (a user
service started with Plasma) listens to KDE's clipboard and hands every copied
http(s) link to JDownloader's local Click'n'Load port 127.0.0.1:9666. Nothing
happens while JDownloader isn't running. Log: `journalctl --user -u
gladsheim-clip-to-jdownloader`.

