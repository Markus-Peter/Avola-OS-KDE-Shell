# Colours in the bar – `bin/avola-partner` (Markus 2026-12-20)

Avola settings → Desktop → **Colours in the bar**:

| Row | Choices | Command |
|---|---|---|
| Bar icons | Text colour (default) · Accent · Partner | `avola-partner icons text\|accent\|partner` |
| Dock halo | Accent (default) · Partner | `avola-partner halo accent\|partner` |

Each **Partner** has its own **◀ ● ▶** stepper (`avola-partner step icons|halo next|prev`), so icons
and halo can use different partner colours. The arrows only show while that row is on Partner.

## The partner colours

They are worked out from KDE's accent (`kdeglobals [Colors:Selection] BackgroundNormal`), so they
follow every theme and every accent, also one picked in KDE's System Settings:

1. **From <theme>**: the theme's own partner (colour-maker role `partner`, e.g. Midgard's contrast
   accent). Only when the theme has one; it is then always first.
2. **Opposite** (hue + 180°).
3. **Near opposite** (+ 210°).
4. **Near opposite** (+ 150°).
5. **Neighbour** (− 25°).
6. **Far neighbour** (− 45°).
7. **Soft** (the accent, light); in light mode **Deep** (the accent, dark).

Lightness 0.60 on dark bars, 0.45 on light bars; saturation 0.5–0.72. The name shows the colour's
hue ("Opposite – blue").

The choice is saved as a position (`opposite`, …), not as a colour: after a theme change the
matching colour for the new accent is used. State: `~/.local/state/avola/bar-colours.json`. The
theme's roles are saved by `avola-colours` in `theme-roles.json`.

## How it is applied (KDE first)

- **Bar icons** are Avola's own buttons (the Avola menu), so their colour is ours.
  - `avola-partner` writes `colourStamp` into the widget's config, which makes it reload; the
    widget then reads `avola-partner json`.
  - In Accent mode the widget uses Kirigami's `highlightColor` directly, so it follows live.
  - When KDE's accent changes, the widget runs `avola-partner refresh` (1.5 s debounce).
  - Covered: the glyphs and the "settings" word. The "Avola" word stays in the accent.
  - **KDE's own tray icons** (volume, network, battery, the bell, weather …, Markus 2026-12-21):
    these are monochrome KDE icons, not ours. They follow the bar-icon colour only through
    PTLA-portal → App icons on Theme colours with "Tray icons: Tinted too": the tinted icon set
    then holds SVG copies with only the text colour changed (see Linux-Apps `ptla/README.md` →
    "Bar icons"). `avola-partner icons|step|pick` runs `ptla --retint` after a change; a login
    check (`ptla --retint --if-changed`) catches new KDE icons after an image update. Text colour
    → no copies, KDE paints them. Generic action icons (arrows, paste) stay KDE's.
- **Dock halo** = the Plasma style's `widgets/tasks.svg`.
  - **Accent:** the image's "avola" style. Its halo uses `ColorScheme-Highlight`, so KDE
    colours it and nothing of ours runs.
  - **Partner on Avola:** `avola-glow` writes the halo with the fixed colour into its own style
    (`avola-glow-a|b`); `avola-glow`'s "plain" shortcut is off while the halo has a partner colour.
  - **Partner on a downloaded theme:** a tiny style `avola-halo-a|b` with only `widgets/tasks.svg`
    and `FallbackTheme=<the theme's style>`, switched with KDE's own `plasma-apply-desktoptheme`.
    `avola-colours` calls `avola-partner refresh --style` after it applied the theme's style, so the
    halo comes back on top.
  - **Runes:** keeps its carved halo; the switch is greyed out.

## The halo's shape (Markus 2026-12-20: "a mix right in the middle between B and C")

Round, stronger, with more light fading. Generated: `avola-partner halo-svg <file> [#colour]`. The
image's `desktoptheme/avola/widgets/tasks.svg` is that output without a colour; write it again
after changing the profile.

- **Why it was oval:** Plasma's task manager makes a dock button `dock height + (left + right
  margin) × icon spacing` wide and the dock height high (`LayoutMetrics.js`, plasma-desktop). The
  old SVG had 8 px borders all round, so its stretched middle was 16 px wider than high.
- **Now:**
  - the left and right borders are 8 px wide and empty;
  - the top and bottom borders are 1 px;
  - the content margins stay 8 px all round (`hint-*-margin`), so the icon keeps its size and its
    gap;
  - with KDE's default icon spacing (Normal = 1), the middle is square, and the halo is a circle.
- **The light:**
  - the button leaves 8 px around the icon;
  - a soft light under the icon (it shows at the rounded corners);
  - the brightest ring right at the icon's edge;
  - a long fade to nothing at the button's edge.
- **Strength by state:**

| State | Strength |
|---|---|
| active (`focus`) | 1.0 |
| hover | 1.0 |
| running (`normal`) | 0.9 |
| attention (KDE's negative colour) | 0.9 |
| minimized | 0.5 |
| launcher hover | 0.4 |
| not running | none |

**Checked offline:** the SVG drawn with QtSvg as FrameSvg puts it together, for 40 and 56 px docks.
**To check in the VM:**
- the halo is round;
- the icon size and gaps are unchanged;
- partner on Avola and on Supernova;
- after an accent change, the partner follows;
- the bar icons change colour at once.

## Downloaded themes: the halo style is the theme's style (VM 2026-12-21)
With Supernova, Dock halo → Partner made the halo of the dock and the task bar vanish: the halo style held
only `widgets/tasks.svg` and `FallbackTheme=<theme>`. Now `write_halo_style()` builds `avola-halo-a|b` as the
theme's own Plasma style – every file and folder (panels, `colors`, opaque/translucent variants) a link to
the theme's, only `widgets/tasks.svg` is ours. Still switched with KDE's `plasma-apply-desktoptheme`.
