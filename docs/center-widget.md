# Avola Center – the clock widget with the drop-down card

Status, decisions and open points, so any session can pick this up.
Plugin id `org.avola.center`, code in `plasmoid/org.avola.center/`.

## What Markus asked for (2026-12-08)

A Caelestia-style middle section in the top bar: the clock, and a wide card
that drops down towards the middle of the screen with:

| Block | Decision |
|---|---|
| Bar | clock and date in a pill (bigger middle section) |
| Open | **on hover** (Caelestia-like); a click also works |
| Calendar | today + month view (Plasma's own MonthView) |
| Quick toggles | caffeine, do not disturb, **tiling**, top/bottom layout, buttons left/right – since 2026-12-08 evening **one row of round icon buttons** like COSMIC's applets, with Avola's own icons (empty cup when caffeine is off, full cup with steam when on); name + state in a line below on hover |
| Theme | **a text field with the theme's name and an arrow left and right** that walks through all themes in a circle (his wish – instead of colour dots); plus Dark / Light |
| Reminder | **small** to begin with: "in N min: text" → notification. No dates, not kept over a reboot (could come later) |
| Media | player controls (any MPRIS player) – built (`MediaBlock.qml`), but **taken out of the card for now** (2026-12-08 evening): the dock settings took its place; "we will get back to the player later" |
| Dock | size (slider, default = as high as the top bar) and behaviour: always shown / hide when covered (default) / always hidden – shows again at the bottom edge ("pressed"; for now Plasma's edge reveal). Each layout keeps its own setting (`avola-dock`, state in `~/.local/state/avola/dock-<layout>`), the layouts read it (`@DOCK_HEIGHT@`, `@DOCK_HIDING@`) |
| System meters | CPU, memory, temperature – "go for it" |
| Power (2026-12-14) | log out / restart / shut down **at once**, three round buttons next to the clock; click arms (filled, "Click again to …"), second click within 4 s does it. Through `avola-power` → systemd, skipping Plasma's "ask every window to close" round that a browser kept blocking ("permanent solution, not one fix per app") |

Buttons call the existing commands, so all of it also works in a terminal.

## How it is built

| File | What |
|---|---|
| `main.qml` | time (shared), hover open/close logic, `exec`, `q()` (shell quoting) |
| `Clock.qml` | the pill in the bar |
| `Clock.qml` (bar) | caffeine · pill with time and date · tiling (since 2026-12-15); the icons switch, only the pill opens the card |
| `Card.qml` | the card: 3 columns – time+power+calendar · do not disturb+world clock · media player+reminder |
| `WorldClockBlock.qml` + `world/` | **World clock** (Markus 2026-12-21), up to 8 places, header V1 · V2 · V3, Soft · Glow, + (search a city), ✎ (× on each place). V1 **Orbit** (`OrbitView.qml`: 24-hour dial, noon on top, your daylight as a slice, bubbles around it with lines to their time), V2 **Map** (`MapView.qml`: Natural Earth land in theme colours, real night shadow `shaders/night.frag`, sun mark, bubbles above/below with lines to the cities), V3 **Watches** (`WatchesView.qml` + `DayWatch.qml`: analog watch per place with a 24-hour day dial, in the grid with the biggest watches – a full grid wins when its watches are at most 15 % smaller, so 8 places are 4 × 2; the rows stay together in the middle). Since 2026-12-23 (Markus) the world clock column is 32 grid units wide and the card 69 × 30 (was 56 × 27): the V2 map (2 : 1, a bubble row above and below) fills its frame top to bottom with the same small border as at the sides; V3 is responsive – 2 places share the whole width, 4 are 2 × 2, 8 are 4 × 2, always as big as the space allows. Soft = accent tints + warm partner for your place (the theme's own partner from `avola-partner json`, else the opposite hue); Glow = fine bright lines, glowing dots, a second partner 60° away with a halo. Same times share a bubble (not while removing). Settings `worldClocks` ("name|country|lat|lon|zone"; old entries = a time zone), `worldView`, `worldStyle`; places also in `~/.local/state/avola/world-clocks.json`. Data: `code/cities.js` (Natural Earth populated places, public domain: 4 598 cities over 40 000 people + capitals; the time zone comes from the position via timezonefinder (MIT) – Natural Earth's own field had mistakes such as Prague → America/Chicago and no zone for Sydney, fixed 2026-12-23), `code/world.js` (Natural Earth 1:110m land), both made by `tools/make-world-data.py`; `code/sun.js` (NOAA sun formulas). Everything follows the minute and draws only while the card is open. |
| `DndBlock.qml` | do not disturb at the top of the card (wraps `DndToggle.qml`) |
| `PowerBlock.qml` | power buttons (arm, then confirm), through `avola-power`; shows its error (e.g. an update holding a shutdown lock) under the buttons |
| `Tile.qml` | look of the blocks |
| `RoundToggle.qml`, `Glyph.qml` | round icon toggle; Glyph draws Avola's own line icons (24×24 SVG paths, QtQuick.Shapes) in theme colours – add new icons there |
| `Block.qml` | Loader for blocks with extra Plasma modules – a missing module shows "… not available" instead of breaking the widget |
| `Exec.qml` | runs commands via Plasma5Support's `executable` engine; puts `~/.local/bin` first in PATH (dev installs) |
| `DndToggle.qml` | DND uses `org.kde.notificationmanager` Settings like the tray does |
| `ReminderBlock.qml` | uses `avola-remind` |
| `CalendarBlock.qml`, `MediaBlock.qml` | loaded through `Block.qml` |

Hover logic: entering the pill opens after 180 ms; leaving pill AND card
closes after 450 ms; never while the reminder text field has focus. A click
within 0.8 s of a hover-open does not close it again.

Tiling: `avola-tiling` switches the KWin script **Kröhnkite** on/off
(kwinrc `[Plugins] krohnkiteEnabled` + `/Scripting` `start` / `unloadScript`,
like System Settings does). Global for all workspaces (COSMIC does it per
workspace – Kröhnkite can't). Kröhnkite itself is built into the image by the
image repo (pinned commit); without it the toggle shows "not installed".

Commands added for it: `avola-caffeine` (user service holding
`kde-inhibit --power --screenSaver`, fallback `systemd-inhibit`) and
`avola-remind` (one `systemd-run --user --on-active` timer per reminder,
notification over D-Bus with `busctl`, critical urgency so it stays).

Both layouts (`top.js`, `bottom.js`) put the widget where the clock was – if it
is installed (`knownWidgetTypes`), else Plasma's clock.

## Plasma APIs used (check these first when something breaks)

No QML tooling in the build sandbox, so these were written from Plasma 6's own
applets and **not yet run**:

- `org.kde.plasma.plasma5support` DataSource `executable` – commands
- `org.kde.notificationmanager` `Settings` (`live`, `notificationsInhibitedUntil`, `revokeApplicationInhibitions()`, `save()`) – DND
- `org.kde.plasma.private.mpris` `Mpris2Model.currentPlayer` (`track`, `artist`, `artUrl`, `playbackStatus`, `canGoNext` …, `PlayPause()`) – private API, may change between Plasma versions
- `org.kde.ksysguard.sensors` `Sensor` with ids `cpu/all/usage`, `memory/physical/usedPercent`, `cpu/all/averageTemperature`
- `org.kde.plasma.workspace.calendar` `MonthView` + `EventPluginsManager`
- Desktop scripting `knownWidgetTypes` in the layouts
- Breeze icon names `caffeine-cup-full/-empty` (fallback `video-display`)

Errors: `journalctl --user -b | grep -iE 'avola|qml'`.

## Testing without an image build

In the VM (Avola installed, logged in to Plasma):

```bash
git clone https://github.com/Markus-Peter/Avola-OS-KDE-Shell ~/avola-kde-shell   # first time
cd ~/avola-kde-shell && git pull && ./dev-install.sh
```

`dev-install.sh` copies widget, commands and layouts into the home folder and
reloads the layout. `./dev-install.sh --remove` takes it out again – do that
once the image contains the same version. Then pin the commit in
`Avola/build_files/versions.env` (`KDE_SHELL_COMMIT`) and build once.

## Status

- 2026-12-16 (VM check, `avola-os-kde-tuxedo-dx:dev`): all blocks load. Fixed the Qt
  warning `Parameter "expanded" is not declared` (main.qml) – `onExpandedChanged` is now an
  arrow function using `root.expanded` (same in the Settings widget).
- 2026-12-08: first version written and tried in the VM: "works close to
  perfect" – all blocks load, hover open/close works, in both layouts.
- Fixed after the test: top → bottom worked, but back to top didn't. The
  layout switch restarts Plasma, which also ended `avola-layout` (started
  from inside Plasma) before it saved "bottom", so the widget kept offering
  "bottom". Now the widget starts the switch as its own user service
  (`systemd-run --user`), and `avola-layout` saves the choice before the
  restart.
- Seen in the VM: Breeze has no `caffeine-cup-*` icons; temperature reads 0 °C
  in a VM.
- 2026-12-08 evening (Markus): toggles smaller, as round icons with own
  icons; tiling toggle added (Kröhnkite – "let's try"). Not yet tested.
- Decided for now: **no Google Calendar** ("not at the moment"). Options
  noted: (A) Akonadi + Google account + PIM events plugin – full sync but
  heavy, with freeze reports; (B) Google's secret iCal address fetched every
  15 min – light, read-only. B was the suggestion for the mini edition.
- Dock not appearing over a maximized window in the VM: wait for the test on
  the TUXEDO (VM pointer may not hit the edge) before changing `dodgewindows`.
- 2026-12-08, after build 48150552477 (Markus): light and dark "the wrong
  way" in the shell – with a light theme, panels/dock/card stayed dark. Cause
  (most likely): the Plasma style was a fixed dark one from Fedora's look, not
  Breeze ("default"), which follows the colour scheme. `avola-theme` now
  switches the Plasma style to "default" when it isn't. To confirm in the VM.
- Same test: dock too big (was 3.2 grid units) → default now as high as the
  top bar (1.8); dock settings in the card instead of the media player.

- **2026-12-15 (Markus: "build the last applet"), rebuilt to the desktop spec:** caffeine and
  tiling moved next to the clock in the bar; the card is do not disturb, calendar, world clock,
  media player (back), reminder, power. **Moved out** (nothing lost): theme rotator → Avola
  Settings' ◀ ▶ and Dark/Light; layout switch, window buttons, dock behaviour → Settings (already
  there); **dock size slider → Settings** (new there); system meters → their own widget. Removed
  files: TogglesBlock, ThemeBlock, DockBlock, MetersBlock. **Weather:** KDE's own Weather widget
  (`org.kde.plasma.weather`) in the top bar, placed by the layouts beside the terminal table (not
  right next to the clock, so the clock stays exactly centred); the place is set in its own
  settings. Not yet run on Plasma: world clock with the real `time` service, the new bar icons.

## Ideas for later

Google Calendar (see Status); reminders with date/time kept over reboots; holidays in the calendar
(EventPluginsManager plugin); weather; network/battery meters; a colour swatch
next to the theme name; config dialog (24 h clock, week numbers).

## 2026-12-19: caffeine, tiling, Do not disturb and the power buttons moved to the Avola menu
The bar shows only the clock pill (roundness = Settings → Pill roundness); the card keeps the
calendar, world clock, media and reminder. See `docs/avola-menu.md`.

## Settings survive a rebuilt bar (2026-12-21)
`avola-layout` removes every panel and builds them new (first login, layout switch, dev-install).
Since 2026-12-21 it reads the `General` settings of every `org.avola.*` widget first and writes them
back onto the new widgets of the same kind – world clock places, terminal buttons, folded settings
sections. The world clock also keeps its places in `~/.local/state/avola/world-clocks.json`.
