# Avola Desktop – the wallpaper plugin

`wallpaper/org.avola.desktop` – a Plasma 6 wallpaper package (`KPackageStructure: Plasma/Wallpaper`),
shown as "Avola Desktop" in Plasma's wallpaper list. It is the **engine** that plays **scenes**;
the pictures of a scene are theme content and live in `Markus-Peter/Avola-OS-Themes` →
`packs/<theme>/scenes/<scene>/` (Runes first). Architecture and names: Claude project
"Linux immutable", `claude/avola-kde-architecture.md`. **Never set it as the default
wallpaper without Markus's OK.**

## Focus blur – radial and linear (v0.3, 2026-12-20)

Markus: a Lightroom-like filter for every background, independent of the theme. Avola settings →
Desktop → Background → **Focus blur: Off | Radial | Linear** (`FocusBlurBox.qml`; Off = the rows
collapse; rows of the other filter are greyed out), **Place on desktop…** (`FocusPlacer.qml`: a
see-through full-screen layer, KDE's own "show desktop" on while it is open; drag the middle / rings /
line; scroll = strength; Esc / Enter), sliders, **Lock screen: Sharp (default) | Blurred too**.

- **Why our own code (KDE first):** KDE's picture, slideshow and picture-of-the-day wallpapers have no
  such filter (KDE's picture wallpaper blurs only the empty bars around a picture that doesn't fill).
  So while Focus blur is on, Avola Desktop shows the background itself: `Source` = picture
  (`PictureView.qml`: a file or a wallpaper package, size by screen shape, dark variant),
  slideshow (`SlideView.qml`: folder, interval, sorted/random, ◀ ▶ via `SlideStart` + `SlideTick`),
  potd (`BingView.qml`: **KDE's own** Picture of the Day backend, `org.kde.plasma.wallpapers.potd`,
  in a Loader), or accent (Supernova). Off = KDE's own plugins exactly as before.
- **Drawing (v0.4, VM 2026-12-20 – v0.3 turned the desktop black):** no own shader any more. The sharp
  scene stays as it is; Qt's `MultiEffect` draws a live blurred copy of it (`ShaderEffectSource` →
  blur up to 64 px) over it, cut by MultiEffect's own mask: an invisible layer item, white = blurred,
  clear = sharp – radial: a `Shape` with a `RadialGradient` (clear up to r, white from r + edge on),
  linear: a `Rectangle` gradient (white on the blurred side, the soft edge running from the line into
  it). `maskThresholdMin 0.5` + `maskSpreadAtMin 1.0` = the mask's alpha 0…1 maps linearly to
  sharp…blurred (else the edge is a hard cut). Centre and line are shares of the screen, radius and edge
  shares of its short side – the same at any resolution.
  - Why v0.3 was black: (1) the invisible `MultiEffect` used as a shader texture gave none
    ("No QSGTexture provided from updateSampledImage()"); (2) `PictureView` listed the package with the
    executable engine, which could be killed before it answered – the folder itself then went into
    `Image.source` ("Cannot open"). Pictures and slideshows are now listed with `Qt.labs.folderlistmodel`,
    and a folder never goes into `Image.source`.
  - Don't name a property `top` (or another anchor line) in an Item – it is FINAL in Qt 6 and the whole
    wallpaper fails to load.
  - **The watch stays sharp:** with the blur on, the accent scene underneath draws no watch, and a
    second `AccentScene` (`pictureOn: false`) draws only the watch above the blur.
  - **Midgard's moving ("living") scenes**, when they come: they go into `scene` like the others and are
    blurred live, frame by frame – nothing extra to do. On a real GPU that's cheap; in the VM (llvmpipe)
    a moving scene plus the blur costs CPU.
  - Checked outside Plasma (PySide6 + Xvfb, Mesa llvmpipe, GL): radial, linear top/bottom, a wallpaper
    package (dark variant picked) and a folder slideshow render; not yet in a Plasma session.
- **State:** `~/.local/state/avola/focus-blur.json`; `avola-wallpaper blur status|off|radial|linear|
  set x= y= r= edge= line= side=top|bottom strength=|lock sharp|blur`; every change shows the active
  background again (`show()`/`plan()` in avola-wallpaper write the desktop and, sharp unless asked, the
  lock screen).
- **To check in the VM:** the blur on llvmpipe; Bing through KDE's backend inside our plugin; the
  slideshow's timing; the placer over all windows (KWin's show desktop) and on a second screen.

## Living wallpapers – motion-1 (v0.5, 2026-12-20, Midgard 2026.12.4)
Contract: `claude/midgard-2026-12-4-shell-handover.md` §3; reference code `claude/midgard-motion-1-reference-player.md`.
A living wallpaper is an accent wallpaper (`accent-layer-1`) with `contents/motion/<mode>/<WxH>.png` and
`scene.json` → `motion` (`format: motion-1`, flow, pulse, particles per mode). `AccentScene.qml`:
- **Motion layer:** RGBA (R flow amount, G direction, B pulse amount, A pulse phase). Qt premultiplies
  alpha when it loads a picture, which would wipe R, G, B where A is low – so `avola-motion-split`
  (bin, plain Python) writes two opaque copies once into `~/.cache/avola/motion/<hash>/<mode>/`
  (`<WxH>-rgb.png`, `<WxH>-a.png`); the package is never changed.
- **Flow + pulse:** `shaders/motion.frag` – value noise (32-cell tiled lattice, smoothstep), base and
  accent layer moved together, then × (1 + B·depth·st·sin(2π(phase + A))). Units: px of a 1920-wide
  picture × screen width / 1920. `sp = 0.2 + 1.6·speed`, `st = 0.3 + 1.4·strength`.
- **Time:** a `FrameAnimation` adds up `dt·sp` (so moving the Speed slider never jumps) into
  `flowCells`, `pulsePhase` (wrapped at 1), `fallT` (wrapped at 600 s) and `swayT` (real time).
- **Rain / snow:** `shaders/particles.frag`, on the GPU: 6 depth layers of cells that scroll with the
  drops, one drop per cell, the same count per megapixel (rain density × 810, snow × 500), sizes,
  speeds, alphas and sway as the reference; the cells repeat after exactly 600 s, so the wrap is seamless.
- **Shooting stars:** `Meteor.qml`, one at a time, as the reference (2–6 s, `every_s / sp`, alpha 1 − q²).
- Motion off (`Motion` false) = the still accent picture; no particles.
- Settings keys (written by `avola-wallpaper`): `Motion`, `MotionSpeed`, `MotionStrength` (0…1). The lock
  screen gets the same plugin and keys, so it moves too.
- Shaders: `qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12` (as `accent.frag`).
- In a VM without 3D acceleration it runs on llvmpipe – it works, but costs CPU; Moving off stops it.
- Open: pause while the desktop is fully covered (battery) – Plasma's own wallpapers don't either.

## Accent wallpapers + the watch (v0.2, 2026-12-20)

Contract: project doc `claude/supernova-accent-wallpapers-watch-handover.md`.

- With **`Package`** set (an `accent-layer-1` folder, written by `avola-wallpaper theme` for
  Supernova's Shockwave / Eclipse / Pulsar), `AccentScene.qml` replaces the Yggdrasil scene:
  - picture = base + KDE accent × grey layer, live (`shaders/accent.frag` →
    `accent.frag.qsb`, baked with `qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12`;
    Qt 6.5+ reads it). The accent fades in 0.4 s on a change.
  - the size with the screen's shape, crop to fill; `images_dark/` + `accent/dark/` when the
    colour scheme is dark.
  - `scene.json` (read with the executable data engine) → `watch.at[size] = [cx, cy, R]`.
    Read when `Package` changes **and** once at the start (`Component.onCompleted`) – QML runs no
    change handler for a property's first value, so before that every Plasma start / login with an
    accent wallpaper already set stayed blank (VM 2026-12-21).
- **The watch** (`WatchFace.qml`, Canvas): styles hands / comets / orbits / stars, hour stars,
  seconds spark (else redrawn once a minute); hands without a tail; glow as a soft shadow.
  Settings `Watch`, `WatchStyle`, `WatchStars`, `WatchSeconds` (main.xml), written by
  `avola-wallpaper` from `~/.local/state/avola/watch.json` (per theme; hour stars per wallpaper,
  default `stars_default` – off on Eclipse).
- The **lock screen** gets the same plugin and keys (`kscreenlockerrc`).
- The settings widget has a copy of `WatchFace.qml` and the shader for its round preview:
  `tests/watch-copies-test.sh` checks they are the same.
- **To check in the VM:** the shader on llvmpipe (no 3D acceleration), the lock screen (does the
  greeter allow the executable data engine? if not, it shows the base colour only).

## Status: v0.1 (2026-12-13)

- Written and checked without Plasma: the QML passes `qmllint` (only the missing KDE modules are
  reported, as expected), the JSON and XML parse, and `node tests/desktop-logic-test.js` passes
  (sun times and the palette table, in several time zones). **Not yet run in a real Plasma
  session** – planned together with the next image build (icons, halo, Plasma style).
- v0.1 combines the first prototype (colour from the clock, glow geometry) with the settings
  page, dynamic mode and colour patterns.
- **No pictures are bundled any more.** They are theme content, and the Yggdrasil logo is under
  review (see "Open points"). The plugin reads them from a scene folder (below); without one it
  shows a plain Avola background colour.

## What it does

Plays the **Carved Yggdrasil** scene:

| Setting | Values | Default |
|---|---|---|
| Light or dark picture | `scheme` (follow the Plasma colour scheme), `light`, `dark`, `dynamic` (dark between sunset and sunrise) | `scheme` |
| Latitude / longitude | degrees, for `dynamic` and the night window | 48.21 / 16.37 (Vienna) – to be replaced by the system location, see below |
| Glow colour | empty = the Avola theme that is applied; or one palette | empty |
| Live colours | the carving glows in changing colours | off |
| Colour pattern | `accent` (fixed), `cycle` (all palettes), `subset` (a chosen set), `breathing` (one colour, pulses), `random` | `cycle` |
| Colours in the cycle | checkboxes, for `subset` | all |
| When the colours change | `always`, or `night` (fixed colour by day) | `always` |
| Seconds per colour | 5 s to 6 h | 3600 |
| Glow strength | 0–100 % | 100 |

- `cycle` / `subset`: the colour is worked out from the clock (from the first prototype), so
  every screen shows the same colour and a restart doesn't reset it. The next colour blends in
  gradually over the whole period (~200 steps, at most 25 fps, at least every 2 s).
- `random`: a new colour every period, never the same twice in a row, cross-faded (1.5 s);
  each screen picks on its own.
- `breathing`: the glow pulses between 55 % and 100 % (3 s each way, not tuned).
- Base pictures cross-fade (1.5 s) when light/dark changes.
- Geometry: base pictures are 2560×1440; glow layers are 852×852 at (854, 294) in that frame.
  The frame is scaled like a crop-to-fill of the base, so the glow lines up on any screen.

## Where the inputs come from

- **Scene files** (`base-dark.jpg`, `base-light.jpg`, `glow-<palette>.png`): themes repo,
  `packs/runes/scenes/yggdrasil/`. The plugin looks in
  `~/.local/share/avola/scenes/yggdrasil` first (dev copies), then
  `/usr/share/avola/scenes/yggdrasil` (the image). **The image build does not copy them
  there yet**; later the theme manager installs scene packs.
- **Active theme:** `~/.local/state/avola/theme` (`<slug> <mode>`, written by
  `avola-theme set`), read every 30 s through Plasma's `executable` engine.
- **Dark or light colour scheme:** luminance of Kirigami's background colour.
- **Palettes:** `contents/code/palettes.js`, generated from the themes repo's `dist/env`:
  `node tools/make-desktop-palettes.js <themes>/dist/env wallpaper/org.avola.desktop/contents/code/palettes.js`.
- **Sun times:** `contents/code/solar.js` (NOAA calculation, about a minute of accuracy).

## Files

| File | What |
|---|---|
| `metadata.json` | wallpaper package, id `org.avola.desktop` |
| `contents/config/main.xml` | the settings (kcfg) |
| `contents/ui/main.qml` | the wallpaper |
| `contents/ui/CrossfadeImage.qml` | two stacked pictures that fade into each other |
| `contents/ui/config.qml` | the settings page |
| `contents/code/solar.js` | sunrise, sunset, day or night (no Plasma imports, testable with node) |
| `contents/code/palettes.js` | palette slugs and accents (generated – don't edit) |
| `tools/make-desktop-palettes.js` | generates `palettes.js` |
| `tests/desktop-logic-test.js` | node tests for `solar.js` and `palettes.js` |

## Try it (VM)

```bash
./dev-install.sh                       # also copies the plugin to ~/.local/share/plasma/wallpapers
mkdir -p ~/.local/share/avola/scenes/yggdrasil
# copy base-dark.jpg, base-light.jpg and glow-*.png from the themes repo,
# branch runes: packs/runes/scenes/yggdrasil/
# then: right-click the desktop → Desktop and Wallpaper → Wallpaper type: Avola Desktop
# or by script (live colours, 20 s per colour):
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s \
  'desktops().forEach(d => { d.wallpaperPlugin = "org.avola.desktop"; d.currentConfigGroup = ["Wallpaper","org.avola.desktop","General"]; d.writeConfig("LiveColours", true); d.writeConfig("SecondsPerColour", 20); })'
./dev-install.sh --remove              # back to the image's versions
```

If it doesn't show up: `kbuildsycoca6 --noincremental` and restart plasmashell (untested).
Errors: `journalctl --user -b | grep -iE 'avola|qml'`.

Test list: light/dark by scheme; `dynamic` switches at sunrise/sunset; `avola-theme set
ember dark` changes the glow within 30 s; `cycle` with 20 s blends smoothly and two screens
match; `breathing` pulses; `random` never repeats a colour; `night` window; glow-strength slider.

## Open points

- **KDE first (Markus's rule):** the manual latitude/longitude must go. Use the system location
  chosen at install – the time zone (e.g. `Europe/Vienna`) and its coordinates from the system's
  time-zone data (`zone1970.tab`) – so wallpaper and weather share one location.
- **9 palettes:** gold and silver were added in the themes repo. `palettes.js` and the tests still
  have 7. Better: read the list from the installed `dist/index.tsv` at run time.
- **Yggdrasil logo:** it has no rune letters, but its top half (trunk with raised branches)
  echoes Algiz and the bottom half (roots) the upside-down form, in a circle. Markus to decide
  (themes chat) – the logo is also used for the splash, login and boot.
- **Plasma API, not run yet:** `WallpaperItem.configuration`, `Kirigami.Theme` in a wallpaper,
  the `executable` engine, `cfg_` properties in `config.qml`. Layout follows Plasma's own
  `wallpapers/color` and `wallpapers/image` plugins.
- **Not in v0.1:** standing-stones scene (Live / Pictures / Still, seasons, sets), Avola
  Settings, theme manager, Bing picture of the day.
