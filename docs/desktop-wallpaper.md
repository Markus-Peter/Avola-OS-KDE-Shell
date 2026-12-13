# Gladsheim Desktop – the wallpaper plugin

`wallpaper/org.gladsheim.desktop` – a Plasma 6 wallpaper package (`KPackageStructure: Plasma/Wallpaper`).
It is the **engine** that plays **scenes**; the pictures of a scene are theme content and live in
`Markus-Peter/themes` → `packs/<theme>/scenes/<scene>/` (Runes first). Architecture and names:
Claude project "Linux immutable", `claude/gladsheim-kde-architecture.md`.

## Status: prototype v0.1 (2026-12-13)

- One scene: **Runes – Carved Yggdrasil**. The carving always glows and blends through the seven
  Gladsheim colours, one colour per `SecondsPerColour` (default 3600 s). The colour comes from the
  clock, so every screen shows the same colour and a restart doesn't reset it.
- Light on resources: two still pictures plus two glow layers whose opacity changes a few times a
  minute – no shaders, so it runs without 3D (VM).
- Settings (`contents/config/main.xml`): `Mode` (0 follow the colour scheme, 1 always dark,
  2 always light) and `SecondsPerColour`.
- The scene pictures (`contents/images/base-*.jpg`, `glow-<palette>.png`) are bundled for now so
  the prototype can be tried on its own. Their source is the Runes pack; once the theme manager
  exists they move out of the plugin and are read from the installed pack.
- Checked only in a QML test harness so far (colours per phase correct). **Not yet tested on a
  real Plasma session** – planned together with the next image build (icons, halo, Plasma style).

## Planned (see the project docs)

- Dynamic mode: switch dark/light at the real sunrise and sunset for the location.
- Live colours: colour patterns (fixed accent, all 7, a subset, breathing, random), speed,
  time window, glow strength.
- Landscape scenes (standing stones): Live / Pictures / Still, seasons, sets and resolutions
  chosen in **Gladsheim Settings** (the planned second panel widget).

## Try it (VM)

```bash
./dev-install.sh                       # also copies the plugin to ~/.local/share/plasma/wallpapers
# then: right-click the desktop → Desktop and Wallpaper → Wallpaper type: Gladsheim Desktop
# or by script:
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s \
  'desktops().forEach(d => { d.wallpaperPlugin = "org.gladsheim.desktop"; d.currentConfigGroup = ["Wallpaper","org.gladsheim.desktop","General"]; d.writeConfig("SecondsPerColour", 20); })'
./dev-install.sh --remove              # back to the image's versions
```
