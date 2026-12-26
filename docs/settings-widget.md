# Avola Settings – the widget (org.avola.settings)

Built 2026-12-15 (build 2). Spec: `docs/desktop-layout.md`, section 1, and the design canvas
"Avola KDE desktop – first throw" (boards Settings / SettingsFull).

## In the bar
◀ **Settings** ▶ in one pill, left of the Avola Center. The arrows step through the
palettes of the active theme (`avola-theme list`), applied 0.7 s after the last click
(`avola-theme set <palette> <mode>`). "Settings" opens the panel (click, no hover).

## The panel since 2026-12-19 (Markus chose "version 1")
One column, Desktop on top; two or three columns when wide, Runes' parts and boot/login looks below:

- **Look** – `ThemeGallery.qml`: theme cards you scroll sideways (◀ ▶ at the edges). **Avola**
  (id `kde`, KDE's own Breeze) is the first card: built in, no download, no delete. Then every
  theme of the signed list (`avola-themes list`) and every theme only on this computer. A card
  shows In use ✓ · Use (`avola-colours use`) · Download / Update (`avola-themes install`) ·
  delete (Remove / Also my presets). Below the cards: Test themes (+ Install a theme file…),
  the themes folder and "check again". Then the theme colour (preset swatches, Dark / Light),
  the active theme's own controls (`ThemeBox.qml`: glow, see-through, unlock / lock, login
  screen), Button strength (theme control), **Windows in theme colour** (Off / Title bar /
  Whole window + strength – KDE's own colour-scheme keys `accentActiveTitlebar` and
  `TintFactor`, written into a copy of the scheme by `avola-look windows`; still in use),
  System sounds, Folder icons.
- **Desktop**: layout, top bar, bar height, button size, **Roundness** (one value for every pill
  and button of our widgets and of this menu – `avola-dock buttons radius`; KDE's own task bar,
  dock and tray keep the Plasma style's corners until Markus OKs own code for that), dock /
  bottom panel, its size, window buttons; **In the bar** (Weather, Terminals, Meters –
  `avola-applets <name> on|off`: takes KDE's widget out of the panel or puts it back at its place,
  the weather keeps its place and units); **Background** (Theme / Bing / Own folder, ◀ ▶,
  slideshow).
- Every slider is `Sleek.qml` (Plasma's slider without a step size, so no tick marks – Markus:
  "keep that in mind for all future builds in the menu"); every button is `PillButton.qml`
  (follows Roundness); small headings are `Sub.qml`.

## Additions, 2026-12-19 evening (Markus: version 2)
- **Look:**
  - Two colour selectors.
    - **Theme colour:** Avola has one (KDE's Breeze), so the swatch is greyed out. A downloaded
      theme shows its surface presets.
    - **Accent colour:** Avola has five, set with KDE's own accent colour setting
      (`avola-colours accent blue|green|red|gold|silver` → `plasma-apply-colorscheme
      --accent-color`): Royal blue `#2556C9`, Emerald `#1F9D6B`, Crimson `#C8323C`, Antique gold
      `#C9A24A`, Bright silver `#CFD4DA`. A downloaded theme shows its accent presets.
  - Then **Mode** (Dark / Light).
  - **From <theme>** (`Sub` + one `Seg` per part): what the active theme brings beyond Avola
    shows up by itself – today the mouse pointer and the sounds (the theme's, or KDE's Breeze /
    Ocean: `avola-colours part cursors|sounds theme|kde`). The theme's backgrounds are in Background.
- **Desktop → Glow and glass:** `GlowStrip.qml` (live strip) and the sliders Glow / shadow,
  Intensity (shown in mm) and See-through → `avola-glow` (see `docs/glow.md`). The theme's own
  glow and see-through sliders are gone from `ThemeBox.qml`.
- `Swatch.qml`: the round swatch, chosen = a ring (no button background).

## The panel before 2026-12-19 (contents/ui/Panel.qml)

Compact blocks in two columns (one when narrow), scrolls when higher than ~44 grid units.

| Block | Controls | Command (only switches KDE settings) |
|---|---|---|
| Theme colour | palette swatches, Dark/Light | `avola-theme set` |
| Look | all parts at once; one row per part (Panels, Icons, Window borders, App controls, Pointer, Sounds, Splash) × Breeze/Smooth/Runes; text colour; windows in theme colour + strength | `avola-look look|part|text|windows` |
| Desktop layout | Top bar + dock / Bottom panel; top bar and dock visibility (always / hide when covered / hidden); window buttons | `avola-layout` (via `systemd-run --user`, it restarts Plasma), `avola-dock bar|behaviour`, `avola-buttons` |
| Background | Theme / Bing of the day / Own picture (KDE's file picker) | `avola-wallpaper theme|bing|own` |
| Boot and login | boot menu, login screen (std1/std2/runes), background (granite/stones), Apply | `pkexec /usr/libexec/avola-system-look set …` – KDE's password dialog every time |

Levels that aren't installed are greyed out (`avola-look parts` says "(missing)").

## Not yet in it
"Shown on the desktop" toggles (the meters and boot table don't exist yet), panel look
sliders (radius/halo/shadow need our generated Plasma styles), focus blur and glow colours
(Avola Desktop isn't the wallpaper yet), sounds extras (Lyre), theme downloads, BOOST.

## Testing without Plasma
`pyside6-qmllint` for syntax; for a run with stubbed Plasma/Kirigami modules see the build-2
session notes (QtQuick.Controls stands in for PlasmaComponents). The real test is the VM.

## Open: window and text colours (Markus 2026-12-15)

"The applet was ok – it was the colours of the window frames mostly, and the text colour to it"
(build 2, Runes palettes). With the clean Breeze image those come from Breeze; the "windows in
theme colour" switch tints with Breeze's highlight. Check once more in the VM; look at it again
properly when the palettes come back.

## Only the selected theme's controls (Markus 2026-12-15, 23:22)
Sections show by the active theme's `controls` (see `docs/supernova.md`): "Theme colour"
swatches (`presets`/`palettes`), Dark/Light (`mode`), "Look" (`look`, text colour `text`),
"Windows" (`windows`, moved out of Look into its own box), "Boot and login" (`bootLogin`), the
Glow / See-through sliders and Unlock (`glow`, `transparency`, `unlock`). In the clean image
(KDE original, no Runes) that leaves Theme, Dark/Light, Windows, Sounds and folders, Desktop
layout, Background. The ◀ ▶ arrows on the bar always stay. With no palettes installed the
tooltip says "Breeze · dark – no theme colours installed, so ◀ ▶ have nothing to step through"
(it was empty before, 2026-12-16).

## Compact layout (Markus 2026-12-15, 23:34: "use too much space … compromise everything a little")
Panel 36 grid units wide (was 48), small type on buttons and labels, labels beside their buttons
(`Field.qml`), button text may wrap onto a second line, buttons share the row by text length
(`Seg.qml`), tighter boxes (`Box.qml`). "Hide when covered" → "Hide if covered".

## Bar height, button size, button strength (Markus 2026-12-17)
Two sliders under "Top bar", one in the theme colour box (moved there the same night – it
belongs to the theme; contract `claude/bar-look-handover.md`):
- **Bar height** (24–64 px, ↺ = default 1.8 grid units) – `avola-dock barsize`. It is KDE's own
  panel height (Edit mode → height), only switched here; `avola-layout` builds the bar with it.
- **Button size** (50–100 %, default 70) – icon size of the bar buttons (caffeine, tiling, ◀ ⚙ ▶,
  the meters' gear, the terminal table) as a share of the bar height.
- **Button strength** (0–100 %, default 12) – the pill behind the bar buttons; hover adds about a
  quarter. Low looks right on the grey presets, higher makes the buttons pop in colour. In the
  theme colour box, only for downloaded themes (control `buttons`); kept per theme. **KDE original
  has no such slider and always the default 12** (Markus 2026-12-17); switching themes
  (`avola-colours use`) re-applies the theme's value.
Size and strength are our widgets' own look: `avola-dock buttons size|opacity` writes them into
every Avola widget's settings (`[General] buttonSize`, `buttonOpacity`) with Plasma's scripting
and `reloadConfig()`, so they change at once; `avola-layout` applies them to new panels.
Coming from the themes (`claude/bar-look-handover.md`): **Bar & dock see-through** 0–100 % (100 =
invisible panel background) as theme control `panels`, and per-preset defaults for the button
strength (control `buttons`). KDE has only Adaptive / Opaque / Translucent for a panel, no slider –
the strength lives in the Plasma style, so the themes' colour-maker writes it. KDE original stays
untouched – no panel see-through there (Markus 2026-12-17).

## Background: theme ◀ ▶, Bing, own folder (2026-12-19, claude/wallpaper-switcher-handover.md)
- **Theme** (default): ◀ ▶ under the buttons step through the active theme's wallpapers
  (`avola-wallpaper theme next|prev`), shown as "2/4 · Gold thread". The choice is kept per
  theme (`~/.local/state/avola/wallpaper-index`). List: what the colour-maker gives
  (`wallpapers`, written by `avola-colours` to `theme-wallpapers`); KDE original and themes
  without a list use the image's wallpapers (`/usr/share/avola/image-wallpapers`, one package
  id per line, else `avola-arches avola-thread avola-ripples avola-folded`, else KDE's F45).
- **Bing of the day**: KDE's Picture of the Day wallpaper, provider Bing.
- **Own folder**: a folder of pictures (`avola-wallpaper own <folder>`). Slideshow off: KDE's
  Image wallpaper, ◀ ▶ step through the folder by name. Slideshow on: **KDE's own Slideshow
  wallpaper** (`SlidePaths`, `SlideInterval`, `SlideshowMode` 0 random / 1 sorted) – ▶ triggers
  KDE's "Next Wallpaper Image" (kglobalaccel, component plasmashell, which also restarts its
  timer); ◀ in sorted order writes the previous picture to the slideshow's `Image` key and reloads
  its folder list (KDE starts a sorted slideshow at that picture); in random order KDE has no
  "back", so ◀ is another random picture.
- `avola-wallpaper info` gives the panel everything as JSON. Theme switches change the
  wallpaper only while the source is "theme".
- **Launcher button**: both layouts set Kickoff's own icon to `avola-os` when the image has that
  hicolor icon (claude/avola-startup-and-logo.md §9) – existing panels after `avola-layout`.

## Login screen with the theme's look (2026-12-20)

Contract: project doc `claude/midgard-dawn-and-login-handover.md` §2. The Avola login (SDDM) stays
Avola's – layout and logo – and can take the current wallpaper and colours.

- **Markus's choice (2026-12-20):** a button, **password every time** – Look → "Login screen: Use this
  look | Avola's own". Theme changes never touch the login by themselves (no "allow without asking"
  rule, the themes chat's no-password idea was not taken).
- `bin/avola-login status|apply|reset` → `pkexec /usr/libexec/avola-login-sync apply --picture <file>
  background=#… accent=#… text=#… entry=#… field=#… dim=#… faint=#… border=#… error=#… [font=<family>]`
  or `… reset`. The helper (image, build chat) checks everything and writes `/var/lib/avola/login/`.
  Without the helper the row is hidden.
- **Colours:** from KDE's own colour scheme (kdeglobals), whatever theme set it.
- **Picture:** what the desktop shows – Avola Desktop saves a still (`~/.cache/avola/wallpaper-still.jpg`,
  4 s after a change, ≤ 1920 px) while it draws something KDE can't (accent / living wallpapers, focus
  blur); else the theme package's biggest picture (dark one in dark mode), the own picture, or KDE's
  picture-of-the-day cache (`~/.cache/plasma_engine_potd/bing*`).
- Splash after login per theme (`<theme>-afterlogin`, e.g. Midgard's "Dawn") is `set_splash` in
  avola-colours – nothing extra for Midgard.

## Effects (2026-12-20)

Markus chose option B: KDE's own window effects plus the Burn My Windows KWin effects (GPL-3, built into
the image by the build chat, pinned and checked every build), all switched from Desktop → Effects
(`EffectsBox.qml`, preview "Effects preview" in the chat).

- **Window effects: Off | On.** Off = KDE's defaults (Scale for open/close, Squash for minimize, no wobble)
  and the group collapses. Wobbliness shows only with Wobbly, the opening choices only with "Its own".
- `bin/avola-effects status|on|off|set move= wobble= minimize= close= open= tint= speed=|sync` – only
  KDE's own settings: `kwinrc [Plugins] <id>Enabled`, `[Effect-wobblywindows] WobblynessLevel` (0–4,
  KDE's presets), Burn My Windows' own `[Effect-kwin6_effect_<nick>] ApplyEffectsOn` (0 open, 1 close,
  2 both) and colour keys, `kdeglobals [KDE] AnimationDurationFactor` (speed, `--notify`); then
  KWin's `org.kde.kwin.Effects` load / unload / reconfigure.
- **Its own opening effect** only when closing is a Burn My Windows effect or Fall Apart: KDE's other
  open/close effects (Fade, Scale, Glide) always do both, two at once would run on top of each other.
- **Effect colour = accent:** the Burn My Windows colour keys get KDE's accent; `avola-colours` calls
  `avola-effects sync` after every theme / accent change.
- State: `~/.local/state/avola/effects.json`. Burn My Windows effects not in the image are simply not
  offered.
- **To check on real hardware** (the VM has no 3D acceleration): every effect, open/close split, the
  accent tint, speed; after each Plasma update the build's check that the effects still load.

## Colours in the bar (Markus 2026-12-20)
Desktop → after "In the bar": bar icons Text colour | Accent | Partner, dock halo Accent | Partner; each
Partner row gets its own ◀ ● ▶ stepper (`BarColoursBox.qml`, `avola-partner`). Details:
`docs/bar-colours.md`.

## Watch (2026-12-20)
The Watch row is always there now. Without watch wallpapers (Supernova 2026.12.4+) it is greyed with
"Comes with the accent wallpapers of Supernova 2026.12.4 and later themes", under its own "Watch" heading;
with them it sits under "From <theme>" as before.

## App icons in the theme's colours (2026-12-20)
PTLA-portal → App icons (Linux-Apps `ptla/`) tints the user's own copies of the app icons and switches
KDE's icon setting to its small theme (`Avola-Tinted-A|B`, Inherits= the user's theme). **Icons first,
then colours (Markus 2026-12-23, option A):** before every theme / accent change `avola-colours` runs
`ptla --retint --accent … --window … --text …` with the colours KDE is about to get (`icons_first`,
~1.5 s, waits for it), then switches KDE's colours – Plasma's icons reload on a colour change, not on
an icon-theme change, so the tray and side panels kept the old icons until hovered when the icons came
after the colours. The partner colour for those colours comes from `avola-partner json --accent …
--mode …`. After the change `ptla --retint --if-changed` redraws only if KDE's colours differ from the
expected ones. Does nothing while the icons are "Original". Still open: changing only the bar-icon
colour (`avola-partner`) or applying in PTLA has no colour change after it – those tray icons update
on hover.

## Effects without 3D acceleration (VM 2026-12-20)
KWin turns its animation effects off on software graphics (llvmpipe, e.g. a VM): `isEffectSupported`
answers false for Wobbly Windows, Magic Lamp and Burn My Windows, and loading them does nothing.
`avola-effects status` reports `canShow` (asked of KWin for `wobblywindows`); the Effects box then
shows "This computer's graphics can't show window effects …" and greys its choices. The settings are
kept. To try them in a VM anyway (slow): `export KWIN_EFFECTS_FORCE_ANIMATIONS=1` in
`~/.config/plasma-workspace/env/`, log in again.

## Folding sections (Markus 2026-12-20)
Every section heading with `fold` (From <theme>, Watch, Glow and glass, In the bar, Colours in the bar,
Background, Effects) has a small arrow at its right end (▾ open, ◂ folded); a click on the heading folds
the part below away. Which ones are folded is kept in the widget's config (`foldedSections`).

## Midgard: Contrast accents, Moving (2026-12-20)
- Look → under Accent colour: **Contrast accents** (switch, only when the theme lists `colours.switches`
  with `contrast`) → `avola-colours contrast on|off`. See `docs/midgard.md`.
- From <theme> → Watch box: **Moving** (switch), **Speed**, **Strength** (0…100 %) – only when the theme's
  wallpapers are living (`watch status` → `living`) → `avola-wallpaper watch motion|speed|strength`.

## Side panels (Markus 2026-12-21)
A full-width part under Look and Desktop: four small KDE panels at the screen sides (left upper, left lower,
right upper, right lower) – `bin/avola-sidepanels` (see its help). Each is a real KDE panel with KDE's
Quick launch widget (icons only; `icontasks` if Quick launch is missing), as long as its apps need, up to
42 % of the screen height. Show = KDE's visibility (Always / Dodge windows / Auto-hide), Position = KDE's
Floating, Size = the panel's thickness. Names are Avola's (KDE panels have none). The panels carry
`avolaSide=<n>` in their own config; `avola-dock` leaves them alone; `avola-layout` builds them again after
new bars. Settings: the switch in the part's title turns all four on or off (works while folded); a card
per panel (switch, name with ✎, place, fold arrow; Show, Position, Size, Apps with + picker, click an app to
remove it); on the left a mini screen drawn from the state (on = lit, Hidden = faint, On the edge = flush;
the apps' icons inside), click a panel there to unfold its card. State: `~/.local/state/avola/sidepanels.json`.
Place (Markus 2026-12-23): upper panels start 80 px under the top bar's lower edge, lower ones 80 px under the
middle of the screen (`GAP`, logical px, the same on every screen: at least 1 cm on 14, 27 and 32 inch; a VM
reports a wrong size in mm, so no real centimetres). Set as KDE's custom length + offset (Plasma ignores the
offset with "fit"), one square cell per app. Per edge only the
thickest always-shown panel reserves space and is moved under the always-shown top bar by KWin; `apply` allows
for it. `avola-dock` runs `apply` again when a bar changes (size, visibility, floating / on the edge). Quick launch
needs `maxSectionCount=1` (0 = no icons). Show "Always" + Floating = KDE's **Windows go below** (Markus
2026-12-23): KDE puts an always-shown floating panel back on the edge as soon as a window touches it, so it
would never look floating; windows going below keep it floating (the panel covers their outer few px). On the
edge, "Always" stays KDE's "Always visible". Kröhnkite keeps 4 px between tiled windows and the screen edges
(`screenGap*`, `avola-tiling`; after the next tiling on/off and a log-in – it reads its settings only at start).
**To check in the VM:** two auto-hide panels on one edge – does KDE show only the one under the mouse?

**PLUG instead of apps (Markus 2026-12-23, `claude/plug-shell-handover.md`):** a card gets "Content: Apps | PLUG"
while PLUG's widget (`org.avola.plug`, Linux-Apps `app-plug/`) is installed – `avola-sidepanels content <n>
apps|plug`, state key `content`. With PLUG the panel holds that widget instead of Quick launch (the other widget is
removed, the apps list stays in the state for switching back), is 3.4 grid units thick by default and as long as
its room allows (up to 42 %) – the strip scrolls itself. If the widget is gone again, the panel shows its apps.
The mini screen draws a PLUG panel full length with "PLUG" along it. PLUG has its own engine since 25 Dec 2026 (Linux-Apps `app-plug/`);
the panel with PLUG was tested in the VM. It comes with the image that brings PLUG.

## Top bar always on the edge, Dock position (Markus 2026-12-21 / 2026-12-23)
The full-width bars – the top bar, and in the bottom layout the panel and the slim top bar – **always** sit on
the screen edge (2026-12-23). KDE puts an "always shown" floating bar back on the edge whenever a window
touches it (plasma-desktop `Panel.qml`: only panels that hide never stop floating), and with animations off it
then lost its halo above it. On the edge they keep a gap of 16 px at the left and right screen sides (KDE's own
custom panel length, centred), so their halo goes round the lower corners, flush only with the top edge.
`avola-layout` and every login (`avola-menu-login`) work the length out again for the screen in use.
Desktop → Bars and dock → **Dock position** (top layout only) = KDE's panel setting "Floating" for the dock
alone (`avola-dock edge float|attach`). A note under "Top bar" says the bar sits on the edge. Side panels keep
their own Position.

## The halo above a floating bar (found 2026-12-23)
Seen in the VM: sometimes the floating top bar had no halo above it. The 1 px "nudge" of 2026-12-21 was not
the reason and is gone. The real cause (VM's Claude CLI, plasma-workspace 6.8.4 `panelview.cpp`): a panel's
floatingness only changes while its floating animation runs; with animations off (Avola's calm mode,
`AnimationDurationFactor=0`) it stays "attached", and `updateEnabledBorders()` leaves out the halo's side at
the screen edge. A KDE bug. `avola-dock nudge` now does the workaround, only while animations are off:
animations on (`--notify`), every floating panel attached and floated again, animations back. It runs a few
seconds after login (`avola-menu-login`), after `avola-layout`'s shell restart and after `avola-dock edge
float`. Tested by hand in the VM: the halo stays. Not covered yet: side panels floated by `avola-sidepanels`
while animations are off.
**2026-12-24:** the same fault with animations on (dock and PLUG's side panel, after a restart). Plasma works out the
halo's sides only when a panel moves or changes size (`updateEnabledBorders()`), not when the floating animation ends.
The nudge now runs at every login, whatever the animations. VM check open.

## Order of the boxes, and as its own window (Markus 2026-12-24)
- **Order:** Desktop · Side panels · Look (themes) · **Background** right under the themes (picture, focus blur, watch, moving) ·
  **Caffeine** · **Animations** last (KDE's window effects + Burn My Windows, `EffectsBox`; was under Windows). Fold keys `background`, `animations`.
- **Columns by width:** one (default, 32 grid units wide), two from 44 (Desktop, Side panels | Look, Background, Caffeine, Animations), three
  from 66, only in the window (Desktop, Caffeine, Animations | Look, Background | Side panels). Positions are worked out in `Panel.qml` (`grid`), not by a
  GridLayout – that leaves holes beside a tall box. KDE saves the pop-up's size when it closes.
- **As a window:** the button beside the pin ("Open as a window"). `main.qml` shows a second `Panel` in a normal window of
  plasmashell; same settings, same folds. Closing it puts it back into the menu; while it is open, the bar's button brings it to the
  front. Its size is kept (`windowWidth`, `windowHeight`). It closes when Plasma restarts (e.g. after switching the layout).
- Looked at and not taken: KDE's `plasmawindowed` – it runs a second copy of the widget with its own, separate configuration.
- VM check: colours of the window, title bar, icon in the dock (may be Plasma's), the bar's button bringing it to the front.

## See-through (Markus 2026-12-22)

Look → Glow and glass → SEE-THROUGH: **Bars and dock** (`avola-glow transparency`), **Pop-ups**
(`avola-glow popups`, ↺ back to the theme's own), **Blur behind** (`avola-glass blur`, KWin's own, greyed
without 3D). Desktop → Windows → **See-through** Active / Others (50 … 100 %, `avola-glass windows <a> <i>`,
KWin's window rules). Details: `docs/glow.md` → "Pop-ups and blur".

## Pointer and window borders (Markus 2026-12-23)
Desktop → "Pointer and window borders" (folds, key `sizes`), under Windows. Thin window edges were hard to
grab and the pointer small on a 4K screen.
- **Pointer size** – slider 24 · 32 · 48 · 64 · 72 · 96 px (sizes the Breeze pointers and the themes' painted
  pointers both come in). ↶ = Avola's default.
- **Window borders** – slider None · Tiny · Normal · Large · Very large · Huge · Very huge; "Theme's own" while
  KDE's automatic size is on (Breeze: no borders). ↶ = Avola's default.
- `bin/avola-sizes pointer <px>|default`, `border <size>|default`, `status` (JSON). KDE first: these are KDE's
  own settings (kcminputrc `[Mouse] cursorSize`; kwinrc `[org.kde.kdecoration2] BorderSize` + `BorderSizeAuto`),
  the same as System Settings → Pointers and Window Decorations. The pointer change is announced with KDE's own
  signal (KGlobalSettings notifyChange 5) and put in the session environment (XCURSOR_SIZE) for apps started
  later; borders: KWin reconfigure.
- `default` deletes the user's value, so the image's `/etc/xdg` default applies again. Avola's defaults
  (build chat): pointer **32**, borders **Large** (`/etc/xdg/kcminputrc`, `/etc/xdg/kwinrc` with
  `BorderSizeAuto=false`). Without them in the image, "default" = KDE's own (24 px, theme's own borders).
- VM check: does the pointer resize at once in KWin and running apps (X11 apps may need a restart)?

## Caffeine (Markus 2026-12-24)
"Caffeine", its own box above Animations (folds, key `caffeine`): Off | three times | No limit,
and a slider for each time (15 minutes to 12 hours, 15-minute steps). The same times as in the cup's right-click menu – see
`docs/avola-menu.md` → "Caffeine's timer".

## GTK apps' own title bars: line and square (Markus 2026-12-24)
Nautilus and other GTK apps draw their own title bar and take the symbols from the icon theme; Breeze's are links to its
arrows. `tools/title-buttons.sh <root>` (called by `install.sh`, so in the image build) replaces Breeze's three
`window-minimize|maximize|restore-symbolic.svg` with a line, a square and two squares, in Breeze and Breeze Dark – themes
built on Breeze get them too. The close X stays Breeze's. Not `dev-install.sh`: GTK 4 ignores the same files in the home folder.
KDE's own windows (KWin's frame) are not touched.

## Margins of the pills (2026-12-25)
Plasma's button takes its margins from its own background; `PillButton.qml` puts a round one in its place, so they were 0 and
the text touched the border ("Reset", "Unlock colours", the watch's preview chips). `PillButton` now sets its own: 0.7 grid units at the
sides when round (0.4 when square), 1.25 × small spacing above and below; `tight: true` for the theme cards; icon-only pills are square.
PLUG has a copy of this file (Linux-Apps `app-plug/`).

## Desktop icons (Markus 2026-12-25)
Desktop → "Desktop icons" (folds, key `icons`), after "In the bar". Off = one row with a wink; on: Home folder | Trash | Open folder (one
width, two lines, the hint beside them), icon size, start left/right, arrange. `Seg` has `equal: true` for buttons of one width.
- **KDE first:** Avola's desktop is KDE's Folder View (`org.kde.plasma.folder`); `bin/avola-desktop-icons` only switches its settings. **Off** = its
  filter "Show files matching" with the pattern `/avola-off`, which no file name can match: nothing is deleted or moved, wallpaper, watch
  and widgets stay. Not done by changing the desktop's type to "Desktop": scripts can't, only KDE's dialog.
- A filter the user had is kept in `~/.local/state/avola/desktop-icons.json` and put back when switched on.
- **Default off.** First login after the update (`avola-menu-login` → `login`): off, unless something other than Home/Trash links is in the
  desktop folder – then nothing changes. Every login repeats "off" for new screens.
- Home and Trash are link files (`avola-home.desktop`, `avola-trash.desktop`) in the desktop folder; KDE's own links are recognised.
- While off, "Add to Desktop" and dropped files still land in the folder; they show once it is on.
- VM check: on/off at once, second screen, Home and Trash open, drag from Files, "Add to Desktop" in the start menu, after a login.

## Bar and dock on every screen, independent workspaces (Markus 2026-12-25)

- **Show on: Main screen | Every screen** (Desktop → Bars and dock) = `avola-layout screens main|every|status`, state
  `~/.local/state/avola/screens` (default main). Real KDE panels, one set per screen; the copies carry `avolaScreen=<n>`
  (Plasma's screen number, 0 = main screen). The layout scripts build per screen (`buildScreen(n)`).
- `avola-layout sync`: adds bars for screens that have none, takes them away on "main", copies the main screen's dock pins,
  weather and Avola widget settings to the others. No Plasma restart. Runs at every login (`avola-menu-login`) and 3 s after a
  screen is plugged in or out (`main.qml`, `screenCount`; only the main screen's Avola menu does it).
- A screen that is unplugged: Plasma itself puts its panels away and brings them back with the screen.
- With "Every screen" each dock shows only its own screen's windows (KDE's `showOnlyCurrentScreen`).
- Side panels stay on the main screen.
- **Workspaces: Switch desktops independently** = `avola-workspaces independent on|off`: KDE's `kwinrc [Windows]
  PerOutputVirtualDesktops` (System Settings → Window Management → Virtual Desktops), KDE's default off. The touchpad swipe
  switches the screen with the mouse (KWin `activeOutput`). Kröhnkite 0.9.9.2 knows only `workspace.currentDesktop`, so tiling
  may go wrong on the other screens – the panel says so while tiling is on.
- PLUG added to an empty side panel becomes PLUG's whole strip (before: Quick launch with one icon).
- Tested with a stand-in for Plasma's scripting only (build, sync, unplug, third screen, rebuild, back), not on real screens yet.

## Clock switch, narrower clock, bars "each its own" (Markus 2026-12-26)

- **Clock** is a fourth switch under "In the bar" (`avola-applets clock on|off`): takes the Avola Center out of the bar and puts it back with its settings
  (world clocks). **Clock: Two lines | One line** = `avola-applets clockstyle stack|line`, config `clockStyle` of `org.avola.center`; two lines is the default.
  The pill is only as wide as its text (before: at least 11 grid units).
- **Bars: All the same | Each its own** (only with "Every screen") = `avola-layout bars same|own|status`, state `~/.local/state/avola/bars`, default same.
  With "own" the dock pins and widgets of the other screens are no longer copied from the main screen (`avola-layout sync`), and the "In the bar" switches and
  the clock style mean the bar on whose screen the menu was opened (`--screen <n>`, `barScreen` in `main.qml`; kept under `screens` in `applets.json`). Bar height,
  dock size, visibility, roundness and colours stay the same everywhere. A new screen starts as a copy of the main screen. Back to "same": the other screens'
  bars are made anew from the main screen's.
- **Fixed:** the other screens' dock showed one blank icon. Plasma's `writeConfig` needs a list for a list setting; as one text ("a,b") the task manager took all pins
  for a single app (`avolaList` in `avola-layout`). The next `sync` repairs a damaged dock.
- Tested with a stand-in for Plasma's scripting (it copies that list behaviour), not on real screens yet.

## Open apps in the dock: all workspaces or this one (Markus 2026-12-26)

- **Open apps: All workspaces | This workspace** (Desktop → Bars and dock) = `avola-layout openapps all|here|status`. Switches KDE's own "Show only tasks from the
  current desktop" (`showOnlyCurrentDesktop`) on every dock; side panels are left alone. Default **all**, so an app that is open elsewhere has its halo on every workspace.
- KDE's setting is the truth: `status` reads it from the main dock, and a change made in the dock's own settings stays. `~/.local/state/avola/openapps` marks that the
  default was set; `openapps login` (`avola-menu-login`) sets it once for docks from before. Rebuilds and new screens take the value over. The same on every screen, also with "Each its own".
- Screens: uses only `readConfig`/`writeConfig`/`widgets()`/`reloadConfig`, which are safe on an unplugged screen's panel (next section), so its dock gets the change too.
- With "Every screen" a dock still shows only its own screen's windows. A click on an open app goes to its window; a new window is in the right-click menu.
- Tested with the stand-in for Plasma (`tests/screens-test.sh`), not on a real session yet.

## ⚠ Panels of an unplugged screen (Markus's laptop, 2026-12-26: Plasma's shell crashed 15 times)

- Plasma keeps the panels of an unplugged screen in `panels()`, with `p.screen` = the old number (≥ `screenCount`). Touching their `height`, `hiding`, `floating`,
  `lengthMode`, `alignment`, `offset` or lengths crashes plasmashell (`Panel::panelConfig()` gives an empty group; KDE bug 529480, open in 6.8.4). Safe:
  `screen`, `location`, `id`, `readConfig`/`writeConfig`, `widgets()`, `remove()`.
- **So: `avolaPanels()` instead of `panels()` wherever one of those properties is used** (`bin/avola-dock`, `bin/avola-sidepanels`). What such a panel misses is
  applied when its screen is back: `avola-layout sync` runs `avola-dock apply` and `edge apply`.
- `bash tests/screens-test.sh` (needs node) plays it through with a stand-in for Plasma that crashes at the same spots. Run it after every change to a panel script.
