# Midgard 2026.12.4 in the shell (2026-12-20)

Contract: project doc `claude/midgard-2026-12-4-shell-handover.md` (themes chat, release
`midgard-2026.12.4`, themes commit `d398398`); motion reference: `claude/midgard-motion-1-reference-player.md`.
Midgard is a colour-list theme like Supernova 2026.12.4 (`docs/supernova.md`), plus:

## Contrast accents (colour-maker 4, themes d398398)
- Each background has two own accents: `surfaces[].accent` (tonal – always the default) and
  `surfaces[].contrast` (an earthy partner: Moss → Amber, Fjord → Copper, …).
- The theme lists the switch in `colours.switches` (`{"id": "contrast", …}`); only then Avola settings →
  Look shows **Contrast accents** (a switch under Accent colour).
- `avola-colours contrast on|off` – kept per theme in `colours.json` → `contrast`. On: the current
  background switches to its contrast accent at once, and every background picked later brings its
  contrast accent; an accent picked by hand still wins. The job gets `"contrast": true`.
- **"Use" on Midgard** → Moss + Light moss, switch off, glow / see-through from `theme.json`
  `style.glow_default` / `transparency_default` (20 / 15) – `avola-glow reset glow=20 transparency=15`.
- The accent row marks both own accents of the background (tooltip "this background's own" /
  "this background's contrast accent").
- The colour-maker's answer field `partner` (the background's contrast accent in the current mode) goes
  into `theme-roles.json` → `avola-partner` uses it as the theme's own partner colour.

## Living wallpapers (motion-1)
Avola Desktop (`AccentScene.qml`) plays them; details in `docs/desktop-wallpaper.md` → "Living wallpapers".
Settings: Avola settings → From Midgard → **Moving** (switch), **Speed**, **Strength** (0…100 %, default 50),
`avola-wallpaper watch motion on|off|speed N|strength N`, kept per theme in `watch.json` next to the watch.
The watch uses `watch.at_by_mode` (night and day spots differ) – in the wallpaper and in the round preview.

## Pointers, sound
- Pointer template as Supernova's: Classic / Flint, busy Moon phases / Ripple (`POINTER_NAMES` gives
  "Moon phases"), defaults Classic + Moon.
- Sound theme: `theme.json` `style.sound.id` (`midgard-struck-stone`) – older themes: `<theme>-pulse`.

## Checks run (2026-12-20, real package `midgard-2026.12.4.gtheme.tar.gz`, sha256 9792617d…)
- `avola-colours use midgard` with colour-maker d398398 → Moss + Light moss, contrast off, glow 20 /
  see-through 15, partner #E0A43C, sound theme midgard-struck-stone, pointer midgard-cursor-….
- `contrast on` → Moss + Amber; `surface fjord` → Fjord + Copper; `contrast off` → Fjord + Light fjord;
  `accent plum` → Fjord + Heather plum.
- AccentScene under Xvfb (Mesa llvmpipe): rain, snow, flow, pulse and a shooting star move; Motion off =
  the still accent picture; `avola-motion-split` output identical to the package's channels.
