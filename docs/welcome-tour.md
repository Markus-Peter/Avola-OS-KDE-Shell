# "Welcome to Avola" – the tour of Avola's own apps (Markus 2026-12-24)

KDE's app, our pages: KDE's **Welcome Center** shows the QML files of `/usr/share/plasma/plasma-welcome/extra-pages/`;
`plasma-welcome --pages 01-Avola,02-Immutable,…` shows only the named ones, in that order. Nothing of KDE's app is changed.
It opens from the app menu ("Welcome to Avola"), never by itself. Request: project doc `claude/avola-welcome-tour-handover.md`.

| Here | Goes to (the image build copies it, not `install.sh`) |
|---|---|
| `share/welcome/pages/*.qml` | `/usr/share/plasma/plasma-welcome/extra-pages/` |
| `share/welcome/images/*.svg` | `/usr/share/avola/welcome/images/` |
| `share/welcome/org.avola.welcome.desktop` | `/usr/share/applications/` |

- **Page type `Welcome.Page`** and `Welcome.Utils.launchApp(<desktop id>)`: in Plasma since 6.4 (source read at v6.8.4).
  The older `GenericPage` / `Controller.runCommand` still work but write a warning.
- **Every page stands alone** – a shared QML file in the extra-pages folder would show up as a page of its own when the
  Welcome Center runs without `--pages`.
- **Pictures:** `tools/make-welcome-pictures.py <Linux-Apps>`, 560 × 280, one for dark and one for light windows (the page
  picks by the window colour). Our own drawings, no words in them except the key caps Meta and A. Don't edit by hand.
  "Make it yours" shows the real wallpapers behind Avola's desktop: Midgard's aurora and Supernova's shockwave, small copies
  in `tools/welcome/` (made from the released themes: base + accent × layer), put into the SVG as data.
- **Length:** at most about 8 lines per page (Markus), in every language – the picture shrinks when the text grows.
- **Texts:** `i18nd("avola-shell", …)`, in the commands' translation file. Names and taglines stay English; the initials
  are drawn in the desktop's accent colour.
- **New app of our own → new page here right away** (Markus 2026-12-24): draw its picture in
  `tools/make-welcome-pictures.py` (a function + an entry in `PAGES`), add `pages/NN-NAME.qml` and its name in `Exec`,
  translate the texts, run the check. It goes into the image together with the app, not before.
- **The Meta key** is written "Meta (Windows)" the first time on a page – many people don't know the name (Markus).
- **PLUG's page lives apart** (`share/welcome/plug/`), because the image build copies every file of `pages/`: it belongs in an image only
  together with PLUG. `tools/welcome-plug.sh <root>` puts it in after PULSE when `/usr/bin/app-plug` is there, and does nothing otherwise.
  Text approved by Markus (Linux-Apps `app-plug/docs/welcome-text.md`); "unplugged" stays English in the rock-star sentence. The guitars – the electric one is
  the guitar Markus built himself – come from PLUG's own paths (`app-plug/tools/plug-mark-paths.json`).
- **Check:** `python3 tests/welcome-tour-test.py` – every page of `Exec` exists, every picture too, every text is translated.
- **Try in the VM:** `sudo bootc usr-overlay` (gone after a restart), copy the three folders as above, then start
  "Welcome to Avola".
