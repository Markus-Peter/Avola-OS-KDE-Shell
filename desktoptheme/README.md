# Plasma style "gladsheim"

KDE's Breeze plus only the **halo around the app icons** in the dock and task bar
(`widgets/tasks.svg`; every other element falls back to Breeze). Markus, 2026-12-15:
the Runes theme is out of the image for now – the system stays clean Breeze – but the
halo stays. `tasks.svg` comes from the Runes generator (themes repo, `kde-themery`,
Runes Smooth, commit 288b311); it draws in the colour scheme's highlight colour
(`ColorScheme-Highlight`), so it follows dark/light and any colour scheme.

The image makes it the default Plasma style; `gladsheim-look` uses it as std1
("Breeze") whenever it is installed. The panel look sliders (radius, halo, shadow)
will be built on this style later.
