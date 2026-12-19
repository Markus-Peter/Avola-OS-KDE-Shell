# The Avola menu (Markus 2026-12-19)

One group of buttons, **always on the panel next to the workspaces** – top layout: in the top
bar; bottom layout: in the bottom panel. No off switch; it moves (and hides) with its panel.
It is the widget `org.gladsheim.settings` (shown as "Avola Menu" in Plasma's widget list):

```
[images] | [log out] [restart] [shut down] | [Avola / settings] | [do not disturb] [caffeine] [tiling]
```

| Part | What | Was |
|---|---|---|
| images | opens the Bootc Image Switcher on the left half (`gladsheim-boottable open`); a dot when a newer image is ready or staged (`gladsheim-boottable check`, hourly) | the Gladsheim Boot Table widget (own bottom-left panel / after the workspaces) |
| log out, restart, shut down | `gladsheim-power`; **one click arms** (red pill, tooltip "Click again to …"), **a second click within 4 s does it** | Gladsheim Center's card |
| Avola settings | two lines ("Avola" / "settings") to stay slim; opens the settings panel. No ◀ ▶ in the bar any more – colours are switched in the panel; no widget tooltip | "◀ Settings ▶" |
| do not disturb | Plasma's own notification setting (as the tray's button: on "for a year" until switched off) | Gladsheim Center's card |
| caffeine, tiling | `gladsheim-caffeine`, `gladsheim-tiling` (KDE's Kröhnkite script + KWin reconfigure) | beside the clock |

**Same look everywhere** (Markus: "make it more consistent"): every pill – clock, meters,
Avola menu buttons, Avola settings, terminal buttons – uses the same three settings
(Settings → Desktop layout):
- **Button size** (50–100 %, default 70) – icon size, share of the bar height;
- **Button strength** (0–100 %, default 12; per theme, not for KDE original) – pill opacity,
  hover +23, on +33;
- **Pill roundness** (0–100 %, default 100 = round ends) – new; `gladsheim-dock buttons radius`,
  widget config `[General] buttonRadius`.
One thin divider between the four parts of the menu.

**Islands (Markus 2026-12-19, after the VM test of 45.20261219.1):** the first try – the tray as its
own panel, the bar with a fixed "custom length" ending before it – left a gap (a tray's width
changes with its icons; KDE has no "fill up to the next panel"). Now the bars are **islands**:
floating "fit content" panels, each drawn by KDE as a pill, none with a guessed length.
- Top layout: left [launcher · workspaces · Avola menu] · centre [clock] · right [meters · weather ·
  terminal table · tray]; the dock as before.
- Bottom layout: bottom left [launcher · workspaces · Avola menu · task bar] · bottom right
  [meters · tray · show desktop]; a slim top island [clock · weather · terminal table].
- Every island hides **on its own** (KDE has no linked hiding): "Always" keeps all; "Hide if
  covered" hides only the island a window covers; "Auto-hide" brings back only the island whose
  edge the mouse touches. Linked hiding (own code, e.g. a KWin script) only after the VM test.
- Tray icons: KDE's "scale with panel height" (`scaleIconsToFit`), so they follow Bar height. The
  islands' corners come from the Plasma style, not from Pill roundness.

**Bottom layout:** the slim top island keeps the clock, the weather and the terminal buttons
(Yakuake drops down from the top).

**To check in the VM:** the islands (look, gaps, each one's hiding), tray icon scaling (`desktopById` of the tray's inner
containment), the menu's tooltips and the 2-click power buttons, the update dot.
