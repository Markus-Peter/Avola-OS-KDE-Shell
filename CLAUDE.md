# Avola OS KDE shell (Gladsheim edition) – notes for Claude

KDE Plasma look for **Avola OS Gladsheim** – the KDE edition of Avola OS ("A Vault Of Lovely
Apps"; renamed from Gladsheim on 2026-12-19). Image repo `Markus-Peter/Avola-OS-KDE` (images
`ghcr.io/markus-peter/avola-os-kde-tuxedo-*`), which pins a commit of this repo. "Gladsheim" stays
the edition's name: Gladsheim Center/Settings, the `gladsheim-*` commands and units,
`/usr/share/gladsheim` and the `org.gladsheim.*` widget ids keep it. What names the whole system
for people says "Avola OS". Colours are NOT defined here – they come
from `Markus-Peter/Avola-OS-Themes` (`dist/`), installed to `/usr/share/gladsheim/themes`.

**Claude CLI in the VM: start with `docs/desktop-intent.md`** – the whole desktop as intended,
and why applets may be missing (panels are built only at the first login → `gladsheim-layout top`).
Report VM findings in `docs/vm-findings.md`.

**THE MOST IMPORTANT RULE (Markus 2026-12-13): KDE first.** Whenever something can
be done with a KDE system setting, use the KDE setting – no code that overwrites or
replaces it. Code that only *switches* a KDE setting for the user is fine (the
setting stays KDE's). Order: KDE setting → KDE widget/app → our own code, and then
only after explaining why. The planned desktop (5 extensions, both layouts) is
specified in `docs/desktop-layout.md` – read it before building any of it.

- Apps that ignore KDE's colours get their own colour files from
  `libexec/gladsheim-theme-apps` (called by `gladsheim-theme`): Firefox
  (`userChrome.css`/`userContent.css` marked blocks per profile; the image
  enables the pref via Firefox's policies.json) and VS Code (a generated local
  "Gladsheim" theme `.vsix`). Colours only – never change app logos.
- `libexec/gladsheim-clip-to-jdownloader` (user service, always on, no toggle –
  Markus 2026-12-11): copied links → JDownloader via Klipper's D-Bus signal and
  Click'n'Load (127.0.0.1:9666), because KWin hides the clipboard from
  background X11 apps.
- **Theme levels (Runes):** `bin/gladsheim-look` applies std1/std2/runes per part
  (Plasma style, icons, window borders, Kvantum, pointer, sounds, splash) with KDE's
  own commands, from the theme's parts map `/usr/share/gladsheim/packs/runes/pack.json`
  (installed by the image from `Markus-Peter/Avola-OS-Themes`, branch `runes`) – never hard-code
  theme ids. `gladsheim-theme set` calls `gladsheim-look apply` so per-palette parts
  follow. State: `~/.local/state/gladsheim/look.json`. Lock screen not applied yet
  (VM check first – a broken lock screen locks the user out).
- **Clean KDE for now (Markus 2026-12-15):** the Runes theme, the Gladsheim colour
  palettes and the logo are **out of the image** (still on GitHub, for later) – the
  system is KDE's Breeze, as slim and fast as possible, while the applets are finished
  one by one. Without palettes `gladsheim-theme set [dark|light]` applies Breeze /
  Breeze Dark (the ◀ ▶ arrows stay, with nothing to step through). **Kept:** the halo
  around the dock icons – Plasma style `desktoptheme/gladsheim` (Breeze + only
  `widgets/tasks.svg`), default via `/etc/xdg/plasmarc`. Splash after login: KDE's.
  No function of the applets is removed. 3D animated backgrounds (sun, day/night)
  come later, tested on the real system, not the VM.
- **The Avola menu** (`plasmoid/org.gladsheim.settings`, "Avola Menu"; always on the panel next to
  the workspaces, both layouts, no off switch – Markus 2026-12-19): image switcher | log out,
  restart, shut down (click twice) | Avola settings | do not disturb, caffeine, tiling. Read
  `docs/avola-menu.md` first. The bars are **islands** (floating fit-content panels, each a pill).
- **Avola settings** (the panel of `org.gladsheim.settings`): theme colour, Look +
  per-part levels, text colour, windows in theme colour, layout, bar/dock visibility
  (`gladsheim-dock bar|behaviour`), window buttons, background (`gladsheim-wallpaper
  theme|bing|own`), and boot/login looks through `pkexec
  /usr/libexec/gladsheim-system-look` (admin password every time). Read
  `docs/settings-widget.md` first.
- **Gladsheim Meters** (`plasmoid/org.gladsheim.meters`, top bar right of the clock / before the tray – moved up 2026-12-17;
  swapped with the terminal table 2026-12-15):
  values and two-minute graphs from KDE's sensor service (`org.kde.ksysguard.sensors`),
  "Details" opens KDE's System Monitor. Read `docs/meters-widget.md` first.
- **Image switcher**: since 2026-12-19 a button of the Avola menu (the Gladsheim Boot Table
  widget `plasmoid/org.gladsheim.boottable` is no longer placed by the layouts); opens the Bootc
  Image Switcher (`Markus-Peter/Linux-Apps`) on the left half via a KWin window rule
  (`bin/gladsheim-boottable`); a dot when a newer image is ready. See `docs/boot-table.md`.
- **Gladsheim Terminal Table** (`plasmoid/org.gladsheim.terminaltable`, top bar right of the
  Center): KDE's **Yakuake** on the right half, driven over its D-Bus API
  (`bin/gladsheim-terminal`); a type button (Claude, local AI) always opens a new tab. Read
  `docs/terminal-table.md` first.
- **Supernova / downloaded themes with colour presets** (`bin/gladsheim-colours`): presets,
  dark/light, glow + transparency sliders, Unlock/Lock own mixes, the colour-maker call;
  `gladsheim-theme` hands list/set to it while such a theme is active. Also `gladsheim-sounds`
  (KDE's `[Sounds] Enable`) and the folder content script (`gladsheim-folder-icons`). Read
  `docs/supernova.md` first; the contract is the project doc `claude/kde-shell-handover-supernova.md`.
- **Theme downloads** (`bin/gladsheim-themes`, Settings → "Get themes"): signed list + theme files
  (format 2), checks, install/update/remove, test switch for unsigned files. Read
  `docs/theme-downloads.md`; the contract is the project doc `claude/theme-downloads-handover.md`.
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
  `Markus-Peter/Avola-OS-Themes`, `packs/runes/scenes/`) and are never bundled here. Markus OK'd
  it as the default wallpaper (2026-12-15) – but only once it works in the VM test. `node tests/desktop-logic-test.js`
  checks its sun times and palettes; `contents/code/palettes.js` is generated by
  `tools/make-desktop-palettes.js` – don't edit it by hand.
- Anything the engine draws uses only runes without a right-wing history (never
  Algiz, Tiwaz, Othala, Sowilo, Hagalaz – see the themes handover).
- Try changes without an image build: `./dev-install.sh` in the VM (home
  folder only, `--remove` undoes it); pin the commit in the Gladsheim repo
  only once Markus is happy.
- Test on a real Plasma session (VM): `gladsheim-layout top`, `gladsheim-theme set
  <theme>`, and the first-login run (`rm ~/.local/state/gladsheim/first-look.done`, log in again).
- Session notes (what was checked/changed, open points for other repos): `docs/notes/` –
  latest `docs/notes/2026-12-16-vm-check.md`.
- Working rules: explain before pushing, push only after Markus's OK; the look
  starts fresh – no Valhalla icon sets.
