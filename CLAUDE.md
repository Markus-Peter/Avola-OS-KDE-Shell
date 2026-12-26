# Avola OS KDE shell – notes for Claude

KDE Plasma look for **Avola OS KDE** – the KDE edition of Avola OS ("A Vault Of Lovely Apps").
Image repo `Markus-Peter/Avola-OS-KDE` (images `ghcr.io/markus-peter/avola-os-kde-tuxedo-*`),
which pins a commit of this repo. **Avola rename (Markus 2026-12-19: "change everything to
Avola"):** the edition was called Gladsheim; since then the commands are `avola-*`, the widgets
`org.avola.*`, the folders `/usr/share/avola`, `~/.local/state/avola`. Transition, still in place:
the old `gladsheim-*` commands are stand-ins that log to the journal (`journalctl -t
avola-old-name`) – remove them once that stays empty; `libexec/avola-rename-migrate` takes a home
folder over once at login; the system helpers use `/var/lib/gladsheim`, `/etc/gladsheim`, the image's
`gladsheim-grub-sync` and `gladsheim-theme` signatures until the image switches (both accepted).
Colours are NOT defined here – they come
from `Markus-Peter/Avola-OS-Themes` (`dist/`), installed to `/usr/share/avola/themes`.

Read `docs/avola-rename.md` for the rename and its transition.

**Claude CLI in the VM: start with `docs/desktop-intent.md`** – the whole desktop as intended,
and why applets may be missing (panels are built only at the first login → `avola-layout top`).
Report VM findings in `docs/vm-findings.md`.

**THE MOST IMPORTANT RULE (Markus 2026-12-13): KDE first.** Whenever something can
be done with a KDE system setting, use the KDE setting – no code that overwrites or
replaces it. Code that only *switches* a KDE setting for the user is fine (the
setting stays KDE's). Order: KDE setting → KDE widget/app → our own code, and then
only after explaining why. The planned desktop (5 extensions, both layouts) is
specified in `docs/desktop-layout.md` – read it before building any of it.

- Apps that ignore KDE's colours get their own colour files from
  `libexec/avola-theme-apps` (called by `avola-theme`): Firefox
  (`userChrome.css`/`userContent.css` marked blocks per profile; the image
  enables the pref via Firefox's policies.json) and VS Code (a generated local
  "Avola" theme `.vsix`). Colours only – never change app logos there. Logo rule (Markus 2026-12-20):
  Avola never ships or shows recoloured logos; users may tint their own icons locally (PTLA
  "App icons", `Markus-Peter/Linux-Apps` → `ptla/`).
- `libexec/avola-clip-to-jdownloader` (user service, always on, no toggle –
  Markus 2026-12-11): copied links → JDownloader via Klipper's D-Bus signal and
  Click'n'Load (127.0.0.1:9666), because KWin hides the clipboard from
  background X11 apps.
- **Theme levels (Runes):** `bin/avola-look` applies std1/std2/runes per part
  (Plasma style, icons, window borders, Kvantum, pointer, sounds, splash) with KDE's
  own commands, from the theme's parts map `/usr/share/avola/packs/runes/pack.json`
  (installed by the image from `Markus-Peter/Avola-OS-Themes`, branch `runes`) – never hard-code
  theme ids. `avola-theme set` calls `avola-look apply` so per-palette parts
  follow. State: `~/.local/state/avola/look.json`. Lock screen not applied yet
  (VM check first – a broken lock screen locks the user out).
- **Clean KDE for now (Markus 2026-12-15):** the Runes theme, the Avola colour
  palettes and the logo are **out of the image** (still on GitHub, for later) – the
  system is KDE's Breeze, as slim and fast as possible, while the applets are finished
  one by one. Without palettes `avola-theme set [dark|light]` applies Breeze /
  Breeze Dark (the ◀ ▶ arrows stay, with nothing to step through). **Kept:** the halo
  around the dock icons – Plasma style `desktoptheme/avola` (Breeze + only
  `widgets/tasks.svg`), default via `/etc/xdg/plasmarc`. Splash after login: KDE's.
  No function of the applets is removed. 3D animated backgrounds (sun, day/night)
  come later, tested on the real system, not the VM.
- **The Avola menu** (`plasmoid/org.avola.settings`, "Avola Menu"; always on the panel next to
  the workspaces, both layouts, no off switch – Markus 2026-12-19): image switcher | log out,
  restart, shut down (click twice) | Avola settings | do not disturb, caffeine, animations (calm mode,
  `bin/avola-animations` – KDE's animation speed + still wallpapers), tiling. Read
  `docs/avola-menu.md` first. The bars are one full-width floating panel each, tray inside (islands tried and dropped, 2026-12-19).
- **Avola settings** (the panel of `org.avola.settings`, since 2026-12-19 two parts: **Look** with
  the theme gallery – Avola = KDE's Breeze built in, downloads in the same cards – and **Desktop**
  with Roundness, "In the bar" switches (`avola-applets`) and the background; sliders are
  `Sleek.qml` without tick marks, buttons `PillButton.qml`; Avola's five accent colours, theme
  colour + accent selectors, "From <theme>" parts; **Glow and glass** = `bin/avola-glow`, read
  `docs/glow.md` – our own small Plasma style for Avola's panel glow/see-through): theme colour, Look +
  per-part levels, text colour, windows in theme colour, layout, bar/dock visibility
  (`avola-dock bar|behaviour`), window buttons, background (`avola-wallpaper
  theme|bing|own`), and boot/login looks through `pkexec
  /usr/libexec/avola-system-look` (admin password every time). Read
  `docs/settings-widget.md` first.
- **Avola Meters** (`plasmoid/org.avola.meters`, top bar right of the clock / before the tray – moved up 2026-12-17;
  swapped with the terminal table 2026-12-15):
  values and two-minute graphs from KDE's sensor service (`org.kde.ksysguard.sensors`),
  "Details" opens KDE's System Monitor. Read `docs/meters-widget.md` first.
- **Image switcher**: since 2026-12-19 a button of the Avola menu (the Avola Boot Table
  widget `plasmoid/org.avola.boottable` is no longer placed by the layouts); opens the Bootc
  Image Switcher (`Markus-Peter/Linux-Apps`) on the left half via a KWin window rule
  (`bin/avola-boottable`); a dot when a newer image is ready. See `docs/boot-table.md`.
- **Avola Terminal Table** (`plasmoid/org.avola.terminaltable`, top bar right of the
  Center): KDE's **Yakuake** on the right half, driven over its D-Bus API
  (`bin/avola-terminal`); a type button (Claude, local AI) always opens a new tab. Read
  `docs/terminal-table.md` first.
- **Supernova / downloaded themes with colour presets** (`bin/avola-colours`): presets,
  dark/light, glow + transparency sliders, Unlock/Lock own mixes, the colour-maker call;
  `avola-theme` hands list/set to it while such a theme is active. Also `avola-sounds`
  (KDE's `[Sounds] Enable`) and the folder content script (`avola-folder-icons`). Read
  `docs/supernova.md` first; the contract is the project doc `claude/kde-shell-handover-supernova.md`.
  **Since Supernova 2026.12.4 (2026-12-20):** colour lists (background + accent pair, colour-maker 4),
  pointers painted from a template (never installed as a cursor theme), accent wallpapers with a
  watch drawn live by Avola Desktop (`AccentScene.qml`, `WatchFace.qml`, shader in `shaders/`;
  the settings widget keeps copies – `sh tests/watch-copies-test.sh`), splash after login the
  theme's or `avola-afterlogin`, never KDE's Breeze. Read the 2026.12.4 section of `docs/supernova.md`.
- **Midgard 2026.12.4** (2026-12-20): Contrast accents switch (`avola-colours contrast`, job key `contrast`,
  answer `partner`), living wallpapers (motion-1: `shaders/motion.frag` + `particles.frag`, `Meteor.qml`,
  `bin/avola-motion-split`; Moving / Speed / Strength in the Watch box), sound id from `style.sound.id`.
  Read `docs/midgard.md` first.
- **Focus blur** (Markus 2026-12-20, Lightroom-like, every background, every theme): Avola settings →
  Desktop → Background → Off | Radial | Linear, "Place on desktop…", Lock screen sharp/blurred.
  `avola-wallpaper blur …`; while on, Avola Desktop shows the picture / slideshow / Bing itself (KDE's
  plugins have no filter). Read `docs/desktop-wallpaper.md` → "Focus blur" first.
- **Login with the theme's look** (Markus 2026-12-20): Look → "Login screen: Use this look | Avola's
  own" → `bin/avola-login` → `pkexec /usr/libexec/avola-login-sync` (image) – **password every time,
  only on the button**; never from a theme change. Read `docs/settings-widget.md` → "Login screen".
- **Effects** (Markus 2026-12-20, option B): Desktop → Effects – KDE's own window effects + Burn My
  Windows (in the image), Off collapses; `bin/avola-effects` only switches KDE's settings. Read
  `docs/settings-widget.md` → "Effects".
- **Colours in the bar** (Markus 2026-12-20): Desktop → bar icons Text colour | Accent | Partner, dock halo
  Accent | Partner, each partner with its own ◀ ▶ (`bin/avola-partner`); the dock halo is round (B/C mix,
  generated by `avola-partner halo-svg`). Read `docs/bar-colours.md`.
- **Theme downloads** (`bin/avola-themes`, Settings → "Get themes"): signed list + theme files
  (format 2), checks, install/update/remove, test switch for unsigned files. Read
  `docs/theme-downloads.md`; the contract is the project doc `claude/theme-downloads-handover.md`.
- **"Welcome to Avola" tour** (Markus 2026-12-24): our pages in KDE's Welcome Center, `share/welcome/` (the image build
  copies them). Read `docs/welcome-tour.md`; `python3 tests/welcome-tour-test.py` checks it.
- **Every new app of our own gets its page in the "Welcome to Avola" tour right away** (Markus 2026-12-24): a page
  and a picture like the others (dark and light), translated, added to `Exec`'s page list. See `docs/welcome-tour.md`.
- **Bar and dock on every screen + independent workspaces** (Markus 2026-12-25): `avola-layout screens main|every`, `avola-layout sync`,
  `avola-workspaces independent on|off` (KDE's own setting); `avola-layout bars same|own` (2026-12-26). Read the last two sections of `docs/settings-widget.md`.
- **Avola's window frame** (Markus 2026-12-26): `window-frame/` – KDE's Breeze frame with line, square and cross in circles, compiled in the
  image build; KDE's Breeze stays beside it. Read `window-frame/README.md`.
- **Panel scripts: `avolaPanels()`, never plain `panels()`, when a panel's size, place or behaviour is touched** – an unplugged screen's
  panel crashes Plasma (2026-12-26). `bash tests/screens-test.sh` after every change; read the last section of `docs/settings-widget.md`.
- Commands talk to Plasma over D-Bus with `busctl --user` (always installed),
  write settings with `kwriteconfig6`, never edit files under `/usr`.
- Layouts are Plasma desktop scripts (`share/layouts/*.js`), run through
  `org.kde.PlasmaShell.evaluateScript`; `@LAUNCHERS@` is filled in by
  `avola-layout`.
- Widgets live in `plasmoid/<id>/` (Plasma 6 QML). The top-bar clock is
  **Avola Center** – read `docs/center-widget.md` first (decisions, APIs
  used, status, how to test). Keep it up to date when you change the widget.
- The wallpaper plugin is **Avola Desktop** (`wallpaper/org.avola.desktop`,
  Plasma 6 `Plasma/Wallpaper` package) – read `docs/desktop-wallpaper.md` first.
  It plays scenes; the scene pictures are theme content (Runes pack in
  `Markus-Peter/Avola-OS-Themes`, `packs/runes/scenes/`) and are never bundled here. Markus OK'd
  it as the default wallpaper (2026-12-15) – but only once it works in the VM test. `node tests/desktop-logic-test.js`
  checks its sun times and palettes; `contents/code/palettes.js` is generated by
  `tools/make-desktop-palettes.js` – don't edit it by hand.
- Anything the engine draws uses only runes without a right-wing history (never
  Algiz, Tiwaz, Othala, Sowilo, Hagalaz – see the themes handover).
- Try changes without an image build: `./dev-install.sh` in the VM (home
  folder only, `--remove` undoes it); pin the commit in the image repo (Avola-OS-KDE)
  only once Markus is happy.
- Test on a real Plasma session (VM): `avola-layout top`, `avola-theme set
  <theme>`, and the first-login run (`rm ~/.local/state/avola/first-look.done`, log in again).
- Session notes (what was checked/changed, open points for other repos): `docs/notes/` –
  latest `docs/notes/2026-12-16-vm-check.md`.
- Working rules: explain before pushing, push only after Markus's OK; the look
  starts fresh – no Valhalla icon sets.
