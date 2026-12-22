# Glow and glass – `bin/avola-glow` (Markus 2026-12-19)

Avola settings → Desktop → **Glow and glass** (version 2 of the previews: a live strip, then
three sleek sliders). The same values for every theme.

| Slider | Range | Command |
|---|---|---|
| Glow / shadow | -100 (shadow) … 0 (flat) … 100 (glow in the accent colour); default 35 | `avola-glow glow <n>` |
| Intensity | 0 … 100 = how far the light or shadow reaches, 0 … about 7.5 mm (6 px per mm at scale 1); default 35 (≈ 2.6 mm) | `avola-glow intensity <n>` |
| See-through: Bars and dock | 0 … 100 % of the bars and the dock; default 20 | `avola-glow transparency <n>` |
| See-through: Pop-ups | 0 … 80 % of menus and pop-ups (every Plasma pop-up: the Avola menu, Pulse, the calendar, the tray …); ↺ = the theme's own (Breeze 15 %, a colour-maker theme half its `transparency_default`); a colour-maker theme stops at 40 % (its pop-ups stay ≥ 60 % solid) | `avola-glow popups <n>\|theme` |
| Blur behind | KWin's own Blur effect strength 1 … 15 (↺ = KDE's default, 15); greyed without 3D | `avola-glass blur <n>\|kde` |

Defaults = Avola's default look ("Soft glow", Markus 2026-12-19, project doc
`claude/avola-default-look-handover.md`); `avola-glow reset` goes back to them, and so does "Use" /
"Reset" on the Avola card (`avola-colours use kde`).

**The look (Markus):** light bleeding, not a line. Right at the panel's edge it is bright and
dense in the accent colour; further out it gets thinner and more see-through. Shadow uses the
same falloff in black. The falloff is `FALLOFF` in `bin/avola-glow`; `GlowStrip.qml` uses the
same numbers.

**How, and why it is our own code:** KDE has no setting for a coloured glow or a see-through
percentage. Plasma draws a panel's background and its shadow from the Plasma style's
`widgets/panel-background.svg`: the 9 frame pieces, plus the `shadow-*` pieces that KWin puts
around the panel, with `shadow-hint-*-margin` saying how far they reach outside.

- For **Avola**, `avola-glow` writes that file into a small Plasma style in the home folder:
  `~/.local/share/plasma/desktoptheme/avola-glow-a` (or `-b`).
  - Its `plasmarc` sets `FallbackTheme=avola`, so the dock halo and everything else still
    come from the image's "avola" style and Breeze.
  - It switches to that style with KDE's own `plasma-apply-desktoptheme`. It uses two names in
    turn, because Plasma keeps a style's SVGs cached under its name.
  - The glow pieces use `class="ColorScheme-Highlight"`, so KDE's accent colour drives them and
    an accent change needs nothing from us.
  - `translucent/` (blur on) and `widgets/` take the see-through value.
  - `opaque/` and `solid/` stay solid, so KDE's own panel opacity "Opaque" still wins.
  - The corners follow **Roundness**: a share of half the lower of bar height and dock size.
    `avola-dock` calls `avola-glow apply --corners` after a size or roundness change.
  - Flat, default see-through and corners ≤ 6 px → the plain image style "avola" (not while the dock
    halo has a partner colour – then this style also carries `widgets/tasks.svg`, see
    `docs/bar-colours.md`).
- For a **downloaded theme** (Supernova …), the values go to its colour-maker through
  `avola-colours` (job fields `glow`, `intensity`, `transparency`, and `radius` = the same corner
  radius as Avola's), and the maker draws its own panels. Colour-maker 3 (themes `2d0f547`) uses
  the same light-bleeding falloff. A Roundness or size change re-applies the theme. Intensity and the light-bleeding look in the maker are the themes chat's part (project
  doc `claude/avola-glow-accents-themes-handover.md`).
- `avola-look`'s Plasma style part calls `avola-glow apply` for Avola instead of switching
  straight to "avola".

**Checked offline:** the generated SVG is drawn with QtSvg, the same engine KDE uses, the way
FrameSvg and KWin assemble it (`/tmp/compose.py` in the session): glow 60/100 at 30/100 %
intensity, shadow, see-through, pill corners. The real Plasma/KWin test is still to do in the VM.

**To check in the VM:**
- The glow around the bar and the dock.
- That the accent change follows (it should, without a new apply).
- Shadow mode.
- See-through with the blur on and off.
- KDE's panel "Opaque" setting.
- Corners at Roundness 0 % and 100 %.
- Floating panels.
- After a log-out, the style is kept (`plasmarc [Theme] name=avola-glow-a|b`).

## Pop-ups and blur (Markus 2026-12-22)

- **Avola:** KDE has no setting for how see-through pop-ups are – the Plasma style draws them. While a
  value is set, the small style also gets `dialogs/background.svg` and `translucent/dialogs/background.svg`:
  Breeze's own files (`/usr/share/plasma/desktoptheme/default`, `.svgz` read too) with only the frame's
  fill changed (Breeze: 85 % solid; every piece in `ColorScheme-Background` scaled by the same factor, so the
  thin edge lines keep their share). Unset = no dialog files = Breeze's.
- **Downloaded themes:** the job now sends `panels` = the bars' See-through (before, the slider went to
  `transparency`, which the colour-maker uses for pop-ups – the bars stayed at the theme's
  `panels_default`) and `transparency` = 2 × pop-ups (left out = the theme's own).
- **Blur behind** and **window see-through** (Desktop → Windows) are `bin/avola-glass`: KWin's
  `[Effect-blur] BlurStrength` and two KWin window rules (`avola-keep-solid` for video players and games,
  `avola-see-through` for every normal window, active/inactive opacity forced), at the end of KWin's rule
  list so the user's own rules win; both 100 % = the rules are taken out of the list. KWin fades the whole
  window (text too) – that is KWin's window opacity, no app-by-app glass.
- To check in the VM: pop-ups at 0 / 40 / 80 with Avola and Supernova; the rules in System Settings →
  Window Rules; mpv / a game stays solid; blur only on a real machine.
