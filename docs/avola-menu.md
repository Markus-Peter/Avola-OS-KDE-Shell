# The Avola menu (Markus 2026-12-19)

One group of buttons, **always on the panel next to the workspaces** – top layout: in the top
bar; bottom layout: in the bottom panel. No off switch; it moves (and hides) with its panel.
It is the widget `org.avola.settings` (shown as "Avola Menu" in Plasma's widget list):

```
[images] | [log out] [restart] [shut down] | [Avola / settings] | [do not disturb] [caffeine] [tiling]
```

| Part | What | Was |
|---|---|---|
| images | opens **SLIDE** (the Bootc Image Switcher's name for people since 2026-12-22, "Switch Lovely Images Directly and Easily"; ids unchanged) compact under the menu, ≈ 30 × 44 grid units, at most the left half (`avola-boottable open`); glyph: three discs sliding along with an arrow; a dot when a newer image is ready or staged (`avola-boottable check`, hourly) | the Avola Boot Table widget (own bottom-left panel / after the workspaces) |
| log out, restart, shut down | `avola-power`; **one click arms** (red pill, tooltip "Click again to …"), **a second click within 4 s does it** | Avola Center's card |
| Avola settings | two lines ("Avola" / "settings") to stay slim; opens the settings panel. No ◀ ▶ in the bar any more – colours are switched in the panel; no widget tooltip | "◀ Settings ▶" |
| do not disturb | Plasma's own notification setting (as the tray's button: on "for a year" until switched off) | Avola Center's card |
| caffeine, tiling | `avola-caffeine`, `avola-tiling` (Kröhnkite: on = its BTree layout, off = its Floating layout – it stays loaded, see below) | beside the clock |

**Same look everywhere** (Markus: "make it more consistent"): every pill – clock, meters,
Avola menu buttons, Avola settings, terminal buttons – uses the same three settings
(Settings → Desktop layout):
- **Button size** (50–100 %, default 70) – icon size, share of the bar height;
- **Button strength** (0–100 %, default 12; per theme, not for KDE original) – pill opacity,
  hover +23, on +33;
- **Pill roundness** (0–100 %, default 100 = round ends) – new; `avola-dock buttons radius`,
  widget config `[General] buttonRadius`.
One thin divider between the four parts of the menu.

**One bar again (Markus 2026-12-19, evening, VM test of 45.20261219.3):** two tries for the tray
are behind us. First the tray was its own pill panel with the bar ending before it (a fixed
"custom length"), which left a gap (45.20261219.1). Then the bars were **islands**, floating
"fit content" pills that each hid on their own (45.20261219.2/.3); Markus didn't like the task bar
in separate pieces. Now each bar is **one full-width floating panel** again, with the tray inside:
- Top layout: launcher · workspaces · Avola menu · ⟷ · clock · ⟷ · meters · weather · terminal
  table · tray; the dock as before.
- Bottom layout: one bottom panel launcher · workspaces · Avola menu · task bar · separator ·
  meters · tray · show desktop; a slim top bar ⟷ clock ⟷ weather · terminal table ⟷.
- Tray icons: KDE's "scale with panel height" (`scaleIconsToFit`), so they follow Bar height.

**Bottom layout:** the slim top bar keeps the clock, the weather and the terminal buttons
(Yakuake drops down from the top).

**To check in the VM:** the one-piece bars (tray inside, no gap), tray icon scaling (`desktopById` of the tray's inner
containment), the menu's tooltips and the 2-click power buttons, the update dot.

## Tiling off (fix 2026-12-19, build chat handover `claude/tiling-off-bug-handover.md`)
After tiling on → off, windows still snapped back to their tiled places although KWin said the
script was unloaded: Kröhnkite is a declarative KWin script, and its JavaScript connections
outlived `unloadScript` in KWin's shared engine (a "zombie"; the next "on" started a second copy).

What `avola-tiling` does now:
- Kröhnkite is never unloaded. "on" switches to its **BTree** layout and "off" to its **Floating**
  layout, both through its own global shortcuts (`KrohnkiteBTreeLayout`,
  `KrohnkiteFloatingLayout`, kglobalaccel component `kwin`). Floating puts windows on the
  normal layer, so `keepBelow` goes off, at their pre-tiling places.
- Its settings (kwinrc `[Script-krohnkite]`): `layoutPerDesktop=false` and
  `layoutPerActivity=false`, so one switch covers every workspace. Its layout order puts the
  chosen layout first, so it starts that way after a login. These are read when Kröhnkite
  starts, so **log out once** after the update; until then the switch covers the current
  workspace only.
- **BTree, not Tile** (Markus 2026-12-22): 1 window full, 2 halves, 3 = one half + two quarters,
  4 = four equal quarters, more keep splitting evenly (5 = 2 + 3, 8 = eight equal). Tile kept the
  first window at half the screen and squeezed the rest into ever thinner strips. Order with
  tiling on: `binaryTreeLayoutOrder=1`, `tileLayoutOrder=2` (Meta+\ cycles to Tile),
  `floatingLayoutOrder=9`; off: Floating 1, BTree 2, Tile 3.
- `unfitGreater=false` (same group, 2026-12-22): windows stay tiled when a slot is smaller than
  their minimum size; they may overlap a neighbour a little (about 24 px with five windows on
  3072×1728). Kröhnkite's default floats the main window instead, even when another window is
  the one that doesn't fit, and it stays floating until toggled or reopened. Also read when
  Kröhnkite starts: after the update, switch tiling on (or off) once, then log out.
- `status` = loaded and the choice is on (`~/.local/state/avola/tiling`; before the fix:
  KDE's `krohnkiteEnabled`).

VM checks:
1. on → off → move a window: it stays where it's dropped.
2. on/off several times quickly: tiling works every time.
3. A tiled window is no longer "keep below" after off.
4. After a log-out with tiling off, windows open floating.
5. After a log-out with tiling on, open five windows including Claude and SLIDE: all stay tiled,
   none floats (a small overlap is expected on small screens).
7. Tiling on: tiled windows 4 px from the screen edges; the top bar stays on the edge with its halo.
6. Tiling on, open windows one by one: 4 windows = four equal quarters (BTree), 5 = 2 left + 3 right.


## Animations button – calm mode (Markus 2026-12-21: "a fast button … in a VM they bring my CPU to boil")
Between caffeine and tiling: a ball with motion lines (animations on) / a paused circle (off, filled pill).
`bin/avola-animations off|on|toggle|status`:
- **KDE first:** switches KDE's own System Settings → General Behavior → Animation speed to *Instant*
  (`kdeglobals [KDE] AnimationDurationFactor=0`, written with `kwriteconfig6 --notify`, KWin reconfigured) –
  Plasma, KWin and its window effects, KDE apps. The value from before is kept in
  `~/.local/state/avola/animations.json` and put back by `on` (KDE's default when there was none).
- **Avola's own:** living wallpapers stand still (`avola-wallpaper` reads the same file; the Moving row in
  Avola settings says so and is greyed); `avola-wallpaper refresh` shows the background again.
- Speed set to Instant in KDE's own settings counts as off too.
- **A lasting preference** (Markus 2026-12-21): off stays off until switched on again – through logins,
  restarts and image updates (both the KDE key and the state file are in the home folder). At every login
  `avola-animations restore` puts *Instant* back if something set KDE's speed again. Effects → Speed while
  off only changes the speed kept for later.

## The switches at login (Markus 2026-12-21)
Animations and Tiling keep their choice (Tiling: as the computer was left – Markus 2026-12-21). **Do not
disturb and Caffeine start off** with every session: `libexec/avola-menu-login` (autostart
`avola-menu-login.desktop`, phase 1) – Plasma's DND `Until` deleted (`plasmanotifyrc`), `avola-caffeine
off`, then `avola-animations restore`. Lock is a one-off action, nothing to keep.

## Lock button, new icons (Markus 2026-12-21)
- **Lock** (padlock) between do not disturb and caffeine: `bin/avola-lock` locks with KDE's own locker
  (`org.freedesktop.ScreenSaver.Lock`, as Meta+L). Caffeine on → paused while locked (screen may sleep),
  switched on again after unlocking (the helper runs as a short user service and polls `GetActive`);
  caffeine off → untouched.
- **Animations**: a person running (on) / standing (off) – glyphs `run`, `stand`.
- **Tiling on**: four tiles (`tile`); off keeps the two overlapping windows (`float`).
- All menu buttons take the bar-icon colour (Desktop → Colours in the bar: Text / Accent / Partner).

## Caffeine's timer (Markus 2026-12-24)
- **Left click** on the cup: on without an end / off, as before. **Right click**: a menu with just the
  three times (2, 4, 8 hours unless changed); a tick marks what runs. The tooltip
  says until when.
- The three times: Avola settings → Desktop → **Caffeine** (fold key `caffeine`), a slider each, 15 minutes to 12 hours in
  15-minute steps, ↶ = 2/4/8;
  kept in the widget's config `caffeineMinutes`. The row above starts and stops it from there too.
- `avola-caffeine on [minutes]`, `on until <seconds since 1970>`, `until` (when it ends; 0 = no end). The user
  service ends by itself (`avola-caffeine wait`, by the clock – time asleep counts). `status` still prints on/off.
- **Lock** pauses it as before; a timer keeps its end, and stays off if that passed while locked.
- Off at every login, timer or not. The menu is Plasma's own (`PlasmaExtras.Menu`).
- VM check: right click on the cup opens our menu, not Plasma's panel menu; Caffeine ends on time.

## Log out (2026-12-23)
`avola-power logout` uses KDE's own logout (`org.kde.Shutdown.logout`, what the Log Out button uses after
its dialog). Before, it only ended the login session (`loginctl terminate-session`); Plasma runs as systemd
user services and kept running, the next login started a second desktop into it and the VM crashed (twice,
VM 2026-12-22/23). KDE's logout asks the apps to close and stops Plasma's services; an app with unsaved work
may ask first. Shut down and restart still go straight to systemd. **VM check:** log out, log in, twice.
