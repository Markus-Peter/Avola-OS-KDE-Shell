# Avola's window frame

KDE's Breeze window frame with other buttons (Markus 2026-12-26: "like Claude has them now", so that Dolphin and VMM look like
Files, Firefox and Claude): line, square, two squares and cross, each in a soft circle of the title's colour (8 %, under the mouse
17 %, pressed 26 %). The close button doesn't turn red.

- **Why own code:** the arrows are drawn in Breeze's C++ (`kdecoration/breezebutton.cpp`); KDE has no setting for them.
- **What is ours:** `buttons.patch` (only `breezebutton.cpp`) and `avola.json`. Shadow, corners, borders, title, KDE's settings and the
  settings page (`breezerc`, `kcm_breezedecoration`) are Breeze's.
- **KDE's Breeze stays** installed and unchanged. Ours is a second decoration, `org.avola.breeze`, called "Avola" in System Settings →
  Window Decorations. If it is missing or doesn't load, KWin takes Breeze by itself (`decorationbridge.cpp`, `s_defaultPlugin`).
- **Who switches it:** `avola-look` (level std1 = Breeze) takes ours when it is installed; `avola-first-look` moves users of KDE's Breeze
  over once. Supernova / Midgard have their own frames (Aurorae) and are not touched.
- **Build:** `fedora.sh <out>` in a Fedora stage of the image build. It must be compiled for every image, against the Plasma version in
  it. When the patch no longer fits, the script fails and the image goes without it.
- **Licence:** Breeze's (GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL; its shadow code GPL-2.0-or-later), the same for our change.
- **Tested** 2026-12-26: compiled against Breeze and KDecoration 6.8.4 / Frameworks 6.32 / Qt 6.11, loaded together with KDE's Breeze in
  one program and drawn (normal, light, maximised, hover). Not yet in a running KWin.
