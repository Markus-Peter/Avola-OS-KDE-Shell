# The Avola menu (Markus 2026-12-19)

One group of buttons, **always on the panel next to the workspaces** – top layout: in the top
bar; bottom layout: in the bottom panel. No off switch; it moves (and hides) with its panel.
It is the widget `org.avola.settings` (shown as "Avola Menu" in Plasma's widget list):

```
[images] | [log out] [restart] [shut down] | [Avola / settings] | [do not disturb] [caffeine] [tiling]
```

| Part | What | Was |
|---|---|---|
| images | opens the Bootc Image Switcher on the left half (`avola-boottable open`); a dot when a newer image is ready or staged (`avola-boottable check`, hourly) | the Avola Boot Table widget (own bottom-left panel / after the workspaces) |
| log out, restart, shut down | `avola-power`; **one click arms** (red pill, tooltip "Click again to …"), **a second click within 4 s does it** | Avola Center's card |
| Avola settings | two lines ("Avola" / "settings") to stay slim; opens the settings panel. No ◀ ▶ in the bar any more – colours are switched in the panel; no widget tooltip | "◀ Settings ▶" |
| do not disturb | Plasma's own notification setting (as the tray's button: on "for a year" until switched off) | Avola Center's card |
| caffeine, tiling | `avola-caffeine`, `avola-tiling` (KDE's Kröhnkite script + KWin reconfigure) | beside the clock |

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
