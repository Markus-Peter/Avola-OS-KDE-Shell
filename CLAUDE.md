# Gladsheim KDE shell – notes for Claude

KDE Plasma look for Gladsheim (Fedora Atomic KDE, repo `Markus-Peter/Gladsheim`,
which pins a commit of this repo). Colours are NOT defined here – they come
from `Markus-Peter/themes` (`dist/`), installed to `/usr/share/gladsheim/themes`.

- Apps that ignore KDE's colours get their own colour files from
  `libexec/gladsheim-theme-apps` (called by `gladsheim-theme`): Firefox
  (`userChrome.css`/`userContent.css` marked blocks per profile; the image
  enables the pref via Firefox's policies.json) and VS Code (a generated local
  "Gladsheim" theme `.vsix`). Colours only – never change app logos.
- `libexec/gladsheim-clip-to-jdownloader` (user service, always on, no toggle –
  Markus 2026-12-11): copied links → JDownloader via Klipper's D-Bus signal and
  Click'n'Load (127.0.0.1:9666), because KWin hides the clipboard from
  background X11 apps.
- The start-up splash after login is `lookandfeel/org.gladsheim.splash`
  (splash-only Look-and-Feel package, default via `share/ksplashrc` →
  `/etc/xdg/ksplashrc`; Markus 2026-12-13). Test: `ksplashqml org.gladsheim.splash --test`.
- Commands talk to Plasma over D-Bus with `busctl --user` (always installed),
  write settings with `kwriteconfig6`, never edit files under `/usr`.
- Layouts are Plasma desktop scripts (`share/layouts/*.js`), run through
  `org.kde.PlasmaShell.evaluateScript`; `@LAUNCHERS@` is filled in by
  `gladsheim-layout`.
- Widgets live in `plasmoid/<id>/` (Plasma 6 QML). The top-bar clock is
  **Gladsheim Center** – read `docs/center-widget.md` first (decisions, APIs
  used, status, how to test). Keep it up to date when you change the widget.
- The wallpaper plugin is **Gladsheim Desktop** (`wallpaper/org.gladsheim.desktop`,
  Plasma 6 `Plasma/Wallpaper` package) – read `docs/desktop-wallpaper.md` first.
  It plays scenes; the scene pictures are theme content (Runes pack in
  `Markus-Peter/themes`, `packs/runes/scenes/`). Never set it as the default
  wallpaper without Markus's OK.
- Try changes without an image build: `./dev-install.sh` in the VM (home
  folder only, `--remove` undoes it); pin the commit in the Gladsheim repo
  only once Markus is happy.
- Test on a real Plasma session (VM): `gladsheim-layout top`, `gladsheim-theme set
  <theme>`, and the first-login run (`rm ~/.local/state/gladsheim/first-look.done`, log in again).
- Working rules: explain before pushing, push only after Markus's OK; the look
  starts fresh – no Valhalla icon sets.
