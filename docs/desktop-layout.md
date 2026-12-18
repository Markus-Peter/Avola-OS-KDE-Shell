# Gladsheim-KDE desktop layout – the spec (Markus, 2026-12-13)

What the desktop should look like and do, collected in the "KDE shell extension project"
chat from Markus's DWG sketch (`Desktop_layout_KDE.dwg`, 16:9, 160 × 90 units) and his answers.
**Nothing here is built yet.** Since 2026-12-14 the themes chat says all theme design decisions are made and
the engine can be built (it works against the `pack.json` contract and falls back to Breeze until parts exist).
The authoritative list of switches and sliders is `claude/gladsheim-settings-spec.md`; this spec adds the desktop,
the extensions and everything decided in the shell chat (sounds row and boot/login background included in the panel).

## THE RULE: KDE first

Whenever something can be done with a KDE system setting, use the KDE setting – no code that
overwrites or replaces it (Markus, until Claude advises otherwise). In practice:

1. Is there a KDE setting? Use it. Code that only *switches* a KDE setting for the user
   (e.g. a panel button that applies KDE's colour scheme) is fine – the setting stays KDE's.
2. Is there a KDE widget or app? Configure it.
3. Only then write our own – and say so, and why, before building it.

## The frame – two layouts

Both layouts always exist; `gladsheim-layout top|bottom` switches (the switch moves into
Gladsheim Settings).

| Place | GNOME-style (top bar + dock) | KDE-style (bottom panel) |
|---|---|---|
| Far left | start button (Kickoff), then workspaces | same |
| Far right | system tray (USB/devices, network, sound, Bluetooth, battery, notifications) | same |
| Running apps | dock at the bottom, grows from the centre with pinned + open apps | bottom panel, centre, grows outwards |
| Our 5 extensions | top bar: Settings, Center, meters; bottom corners, each its own small bar: boot table bottom-left, terminal table (terminal + Claude) bottom-right; the dock in the middle holds only apps (Markus 2026-12-14) | bottom panel: boot table after the workspaces, terminal table before the tray, apps in the centre; Settings, Center, meters also present, with a "when does it show" setting like the dock (slim top bar that hides like a dock – assumed 2026-12-14) |

- **Workspaces:** KDE virtual desktops, 4 to start (already set at first login, one row),
  shown by KDE's Pager with numbers. Shape changed later through the Pager's own options.
- **Running apps:** KDE's Icons-only Task Manager. GNOME-style: panel "fit content, centred"
  (already so). KDE-style: flexible spacers on both sides so it grows from the centre (to do).
  Running apps are always shown in the dock.
- **Panel look** (Markus 2026-12-14, "Desktop layout" step, live example on the canvas): four sliders
  for the bars, the dock and the panels' pop-ups – **Transparency** (smooth level; KDE itself only
  offers Adaptive / Opaque / Translucent, which stays available), **Corner radius** (0 = sharp
  edge, 100 = circle / stadium shape), **Halo** (glow in the theme colour) and **Shadow**. KDE has
  no setting for radius, halo or shadow – they come from the Plasma style, so Gladsheim writes your
  values into its own panel styles (Breeze-coloured, Carved, Runes) and applies the result with
  KDE's `plasma-apply-desktoptheme`. With a foreign theme only KDE's opacity steps remain.
  **Per level (Markus 2026-12-14, option b):** the sliders work on std1 (Breeze-coloured) and std2
  (Runes Smooth); on the **runes granite** level radius, halo and shadow are greyed out – the carved
  stone keeps its designed shape. Transparency works on every level.
- **Other global themes** (e.g. "Lucid", 2026-12-14): the panel reads KDE's real settings, so a
  foreign theme shows as a 4th choice ("Lucid") per part. **No "Back to Gladsheim" banner** (Markus
  2026-12-14) – going back = picking Gladsheim in the panel's theme choice.
  Parts the theme lacks (login, boot, icons …) stay Gladsheim. Our extensions keep working in the
  theme's colours. Danger: KDE's "use desktop layout from theme" replaces our panels → a start-menu
  entry **Restore Gladsheim layout** (`gladsheim-layout top`). Idea on the canvas: a **Themes** step
  with library, mixer (each part from any installed theme) and a safe **import** (KDE Store link or
  file; shows what's inside first; never applies layout scripts; widgets with code not installed).
- **Bar height:** the DWG is schematic. A height switch in Gladsheim Settings sets KDE's panel
  height (as `gladsheim-dock` does).
- **Gaps:** even, on every screen format – KDE flexible spacers. The clock stays exactly centred
  (Markus 2026-12-14); the gaps beside it may differ.
- **Several monitors:** a switch in Gladsheim Settings; default: panels on all monitors.

## Wallpaper glow colour (Markus 2026-12-13)

- **Live colours are on by default** – the carving always glows, even by day, cycling through
  all palettes.
- The glow-colour picker (Gladsheim Settings → Desktop) shows a **rainbow symbol** first, then the
  palette colours. Picking a colour stops the cycle and fixes the glow to it; picking the rainbow
  turns the cycle back on.
- **The ◀ ▶ arrows include the rainbow as a stop** (Markus 2026-12-13, option B): … Gold → Silver →
  rainbow → Gladsheim → … Landing on a colour sets the theme colour (KDE's colour scheme) and
  fixes the glow to it; landing on the rainbow starts the glow cycle, while the theme colour stays
  at the last real colour (KDE needs one fixed colour scheme).
- To do in the plugin: `LiveColours` default `true` (v0.1 has `false`); the picker writes
  `LiveColours` + `Palette`.
- Layout switch, window-button side and dock settings live in **Gladsheim Settings**, not in the
  Center card (the themes chat's settings list predates this decision).

## Icons

- Every icon of our extensions and in the Gladsheim Settings panel is drawn in the **theme
  colour** and changes with it (Markus 2026-12-13) – e.g. caffeine, tiling, the theme arrows,
  the panel toggles. App icons stay the apps' own (or Runes icons, per the icon switch).

## Pop-up panels – common rules

- Only **one** pop-up open at a time (KDE pop-ups close when they lose focus). Exception: the
  terminal (a window).
- A **left-hand** extension opens on the **left half** of the screen, a **right-hand** one on the
  **right half**; the Center opens **centred under the clock**.
- Width: half the screen. Height: as much as the content needs, up to the full height.
- KDE-style layout: the same rules, opening upwards from the bottom.
- Keyboard shortcuts: KDE's own "activate widget" shortcut per extension; Yakuake's own (F12).
- Placing a pop-up on a screen half may need our own pop-up window – check KDE's first.

## 1. Gladsheim Settings (top bar, left of centre)

- **Collapsed:** ◀ previous palette · **Settings** (opens the panel) · ▶ next palette.
  The arrows change **only the theme colour** (9 palettes: gladsheim, ember, moss, glacier,
  bloodmoon, copper, aurora, gold, silver) via KDE's colour scheme – dark/light stays.
- **Panel contents:** everything to set up the desktop and the themes –
  - **Shown on the desktop** (Markus 2026-12-13): one toggle button per extension – Center,
    System meters, Boot table, Terminal table – each with a fitting icon. Gladsheim Settings
    itself has no toggle: it is always shown. KDE first: showing/hiding adds or removes the
    widget from KDE's panel (panel script), nothing of our own;
  - **Background blur** slider (0–100 %, no previews) over the desktop picture – our wallpaper
    plugin's feature, since KDE's wallpaper has no blur setting of its own (to check in Plasma
    6.8); applies to every scene the plugin plays, incl. own pictures. Modes: **Off / Even /
    Focus**. Focus (asked 2026-12-13, example on the design canvas): a sharp centre that blurs
    outwards – settings Strength, Sharp area, Soft transition, Shape (ellipse/circle) and the
    Sharp centre: "Follow the scene" (a focus point each scene declares in `scene.json`, e.g.
    the stone circle), Centre, Left/Right third, or placed by dragging on a small screen outline.
    Built in the plugin as a blurred copy of the picture over the sharp one, masked by a radial
    gradient (Qt Quick MultiEffect); worked out once per picture change, so it costs almost
    nothing while the desktop runs. Without 3D (VM) effects may be unavailable – then no blur;
  - **Look** switch (std1 Breeze / std2 carved / runes) plus per-part switches, text-colour
    switch (see `claude/kde-shell-handover-from-themes.md`);
  - **dark / light** toggle (applies KDE's light or dark colour scheme);
  - **Windows in theme colour** (Markus 2026-12-15): **Off** (default) · **Title bar only** · **Whole
    window** (+ strength slider). KDE first: KDE's own colour settings "accent colour on title bars" and
    "tint all colours with the accent colour" (exact names to check in the VM) – the switch only sets them.
  - **Text stays standard** white/black (per dark/light) by default; the text-colour switch keeps its
    theme-colour option, but it does not reach app controls (Kvantum) – fine for now (Markus 2026-12-15).
  - scenes, wallpaper sets (set-selection table), downloads, own pictures, Bing via KDE's
    Picture of the Day, day cycle (see `claude/runes-icon-theme.md`, "Planned: Gladsheim Settings");
  - **layout switch** (top / bottom), **window-button side** (KDE's own setting),
    **dock settings** (KDE panel height + visibility), **bar height**, **monitors** switch.
- Where a setting belongs to KDE, the control changes KDE's setting (or opens its System
  Settings page) – never a second copy.

## 2. Center (top bar, middle)

**Rebuilt 2026-12-15** to this list (`docs/center-widget.md`): bar caffeine · clock · tiling; card
DND, calendar, world clock, media, reminder, power; weather = KDE's Weather widget in the top bar.

**Swap (Markus 2026-12-15):** the **terminal table** now sits in the top bar right of the centre
(Yakuake drops down right under it), the **system meters** moved to the bottom-right corner
(and on 2026-12-17 up into the top bar, right of the clock, before the weather – Markus)
(top layout) / before the tray (bottom layout).

- **Collapsed:** ☕ caffeine · clock and date · tiling on/off. (Weather may add a fourth item.)
- **Card:** do-not-disturb (top; KDE's own DND) · calendar (KDE's) · world clock, 3–4 cities
  (KDE Digital Clock's time-zone list) · weather, home + another place (KDE's weather service) ·
  reminder (bottom; our `gladsheim-remind`, check for a light KDE alternative – Akonadi is too heavy).
- **Approach:** try A (KDE's own clock pop-up, weather as its own KDE widget) first; because DND
  and the reminder must be in the card, B (our card showing KDE's calendar, time zones and
  weather) is likely. All settings stay in KDE either way. Sketch both.
- **Caffeine:** today our own inhibition via `kde-inhibit`; check flipping the Power and Battery
  applet's own "block sleep" switch instead, so both always agree.
- **Tiling:** Kröhnkite on/off – already KDE's own KWin-script setting. KWin's built-in tiling is
  manual zones, not automatic.
- **Location:** the system location chosen at install (time zone → coordinates from the
  time-zone data); shared with the wallpaper's sunrise/sunset. Users can change the weather
  place in KDE's weather setting.
- **Media player back in the card** – part of the first engine build (Markus 2026-12-15; reuse
  `MediaBlock.qml`). KDE's media controls also stay in the tray.

## 3. System meters (top bar, right of centre)

- **Collapsed:** system settings (opens KDE System Settings) · CPU · GPU · RAM · CPU temperature ·
  GPU temperature · disk (read/write, added 2026-12-13) · network (live traffic; connecting
  stays in the tray).
- **Panel cards:** CPU · GPU · memory · disk · network (temperatures inside the CPU and GPU cards).
- **Panel:** the same values as real graphs over time, in the style of COSMIC's system monitor
  (Markus's screenshot 2026-12-13; "can be smaller, but I like the style"): one rounded card per
  resource – a line/area graph on a faint grid on the left; on the right the name, the device
  (e.g. "AMD Ryzen AI 9 365"), the values as small pills or lines (usage %, clock, temperature;
  used / total), the top process for that resource (icon, name, value), and a "Details ›" link.
  Graph colour = the theme accent. "Details" opens KDE's System Monitor on the matching page.
- **KDE first:** KDE's sensor service (ksystemstats) and its chart parts – no own measuring.
- **Sketches:** at least 3 options for the collapsed buttons (number, ring, mini graph, bar),
  dark and light, with a note field.
- **Check:** GPU usage and temperature on the TUXEDO (AMD) and the ROG (NVIDIA, needs NVIDIA's
  tools in the image) – real hardware, the VM has no real GPU.

## 4. Boot table (bottom-left corner) – opens the Bootc Image Switcher (Markus 2026-12-14)

**Built 2026-12-15** (`plasmoid/org.gladsheim.boottable`, `docs/boot-table.md`; the app in
Linux-Apps) – VM test next.

- **Collapsed:** one button (no status buttons) in its own small bar in the bottom-left corner
  (bottom-panel layout: after the workspaces). A dot shows when a newer image is ready.
- **Click:** opens the **Bootc Image Switcher** app (section 6) on the left half, rising above the
  button – the same place and look as the pop-up panels. KDE first: the place comes from a KWin
  window rule; clicking again or elsewhere closes it.
- **The app is its own project** (Markus 2026-12-14: "hosted separately … I could use this app as
  well in another build"): repo `Markus-Peter/Linux-Apps`, folder `bootc-image-switcher/` – its
  README there is the app's spec. The boot table only starts it. "System images" in Gladsheim Settings
  starts it too; it is also in the start menu.
- **Every change asks for the password** in the desktop's own password dialog (on KDE: KDE's polkit
  agent; `auth_admin` every time, nothing remembered); the dialog shows the exact command.
- The most-used apps come from KDE's own start menu ("Frequently used") – the app table is gone.
  "Shown on the desktop" lists **Boot table** instead of App table.

## 5. Terminal table (bottom-right corner)

**Built 2026-12-15** with Yakuake (`plasmoid/org.gladsheim.terminaltable`, `docs/terminal-table.md`) –
it slides from the top over the right half (Yakuake can't open from the bottom); VM test next.

- **Collapsed:** one button per terminal type (Terminal, Claude CLI, later more), in its own small bar
  in the bottom-right corner (moved out of the dock, Markus 2026-12-14).
- **Opens** a terminal over the right half of the screen; default height half the screen,
  draggable up to the top panel. Tabs along the top; "+" opens a new tab of a chosen type.
  The Claude CLI button always opens a **new** Claude tab; earlier chats via Claude Code's own
  `claude --continue` / `claude --resume` (our commands can build on them).
- Clicking elsewhere **hides** it; all tabs and chats keep running.
- **Tab types** (each a Konsole profile – KDE setting, no code; shown only if installed):
  Terminal · Claude CLI · Claude CLI (local, LM Studio: `ANTHROPIC_BASE_URL=http://localhost:1234`,
  LM Studio ≥ 0.4.1) · local AI chat (`lms chat`) · later Codex, OpenCode, Ollama.
- **Terminal:** try **Yakuake** (KDE's; width, right-half position, height, tabs, hide on focus
  loss and F12 are its own settings).
- **Research point:** Yakuake only slides down from the top – opening from the bottom has been a
  KDE feature request since 2007 (bug 150631). Test in the VM whether a KWin window rule can pin
  it to the bottom without breaking it. Fallback: Konsole + a KWin window rule (opens anywhere,
  no animation); hide-on-focus-loss then via a small KWin script (ask first).
- **Check:** LM Studio is a Flatpak in the app policy – its server (port 1234) is reachable from
  the host; whether `lms` is on the command path from a Flatpak install is to be tested.

## Daily Bing picture as background (Markus 2026-12-15)

- A background option **"Bing picture of the day"** in Gladsheim Settings → Desktop. KDE first: KDE's
  own **Picture of the Day** wallpaper (from `kdeplasma-addons`, provider Bing) – it downloads the
  picture daily by itself; we only switch the desktop to it. Check that the image has it.
- **It overrides the themes:** once switched on it stays, also when the theme, palette or Look level
  changes, until the user switches back to "Theme background". The engine keeps one setting –
  background source = `theme | bing | own` – and `gladsheim-theme` never touches the wallpaper unless
  the source is `theme`.
- Gladsheim Desktop's own features (live glow colours, focus blur, scenes) don't apply to the Bing
  picture; KDE's plugin shows it as is. Optional later: the same picture on the lock screen.

## Theme downloads – one file per theme (Markus 2026-12-15, plan)

- Future themes live on Markus's GitHub. Gladsheim Settings gets a **theme list** (drop-down /
  library) of the themes available there; a theme only appears as a choice in the Look switches
  **after it is downloaded**.
- **One file = the whole theme.** The KDE-Themery package (`.tar.gz` + `SHA256SUMS`) must carry
  every part the engine applies (`pack.json` + all parts per level), so after one download the theme
  can be applied completely. Large extras (more wallpaper sets) can be offered as optional downloads.
- **Only own, signed themes** in the list: each package is signed; the engine checks the signature
  with the key shipped in the image before installing (theme packages can contain code). The list
  itself is a signed index on GitHub (a fixed release in `Markus-Peter/Avola-OS-Themes`), read when the panel
  opens. Foreign themes stay the separate, careful "Themes import" idea.
- **Where it installs:** per-user parts under `~/.local/share/…`; system parts (boot menu, login) with
  the admin password into `/var/lib/gladsheim/themes/` – GRUB via `gladsheim-grub-sync`, SDDM via its
  theme-folder setting (to check). The **boot splash can't come from a download** (it lives in the
  image's start-up files) – a downloaded theme uses the image's splash unless the image ships it.
- Contract to agree with the KDE-Themery chat: folder layout inside the package, `pack.json` fields,
  signature format, index format. **Proposal from the KDE-Themery chat (2026-12-15):
  `claude/kde-themery-package-format.md`** – our own signed archive `<theme>-<version>.gtheme.tar.gz`
  (a Look-and-Feel package can't hold icons, pointers, sounds, Kvantum or borders). Decided by Markus:
  a GitHub Actions workflow signs (key in a protected environment), plus a plain-KDE output as an
  option. Still open: signature tool (`ssh-keygen -Y` proposed, or cosign). Shell side to check in the VM.

## BOOST – save RAM and graphics (idea from the KDE-Themery chat, Markus OK to hand over 2026-12-15)

- **Why:** switching the theme to Breeze alone saves little RAM. Themes are only files, loaded while active (estimate: a few MB to tens of MB, mostly the granite pictures; not measured). The things that run all the time cost more: the **Gladsheim Desktop** wallpaper (live glow colours, focus blur, dynamic day cycle) and our **extensions** in the bars (Center, system meters, boot and terminal tables). Disk space stays used either way.
- **Name: BOOST** (Markus 2026-12-15). Hovering shows what it does, e.g. *"Boost: switches to KDE's plain look, a still wallpaper and only the extensions you chose, to free memory and graphics power. Click again to bring everything back."*
- **Where to find it while Boost is on** (Markus asked 2026-12-15): Boost changes only the look, the wallpaper and which extensions show. The panels and **Gladsheim Settings stay**, because Gladsheim Settings has no hide toggle. So the BOOST button is always in the same place: on the Gladsheim Settings button in the top bar, drawn in plain Breeze style while Boost is on. Two more ways back, in case the panel is gone (e.g. a foreign theme replaced the layout): a start-menu entry **"BOOST on/off"** and a KDE keyboard shortcut (KDE's own shortcut setting, key to settle). Both run the same command, `gladsheim-boost on|off|toggle`.
- **It never switches itself off** (Markus 2026-12-15): Boost stays on until the user clicks it again, also after a restart or a new login. No timer, no automatic return.
- **What:** one button in Gladsheim Settings. It switches in one step:
  - Look → std1 (KDE's Breeze), or any KDE global theme the user picks;
  - wallpaper → a still picture through KDE's own Image wallpaper (no live colours, no blur, no day cycle);
  - extensions → only the ones the user ticks (uses the existing "Shown on the desktop" toggles).
- **Back:** a second click restores the earlier state exactly. The engine saves the previous settings before switching.
- **KDE first:** every step only changes KDE settings (global theme, wallpaper plugin, panel widgets). No own code that replaces them.
- **To do in the VM:** measure RAM and GPU use with Gladsheim full vs. Light, so the panel can show the real saving instead of a guess.
- **Background helpers keep running** (Markus 2026-12-15): Boost does not pause the meters' sensor polling, the JDownloader clipboard helper or other helpers.

## Start-up, login and logo (Markus 2026-12-14)

- **Use the Runes parts** from the themes chat for login (`runes-login-*`, SDDM) and the splash
  after login (`runes-afterlogin-*`, default std2). Our own `lookandfeel/org.gladsheim.splash`
  is **replaced** (not a 4th choice): remove it and its `/etc/xdg/ksplashrc` default once the
  Runes splash works in the VM; update the image's file check (`40-look.sh`) at the same time.
- **Logo:** the new Yggdrasil logo used in the Runes parts (tree with branches and roots in a
  ring) is the one – the older logo's resemblance to Algiz is settled by it. The shell's logo file
  (`/usr/share/gladsheim/branding/gladsheim-logo-yggdrasil.svg`) must be the new one.
- **Lock screen (Markus 2026-12-14, option c):** check in the VM whether KDE still accepts a
  lock screen from a Look-and-Feel package. Yes → the Runes lock screens with the level switch.
  No → KDE's own lock screen in our colours, wallpaper and Plasma style (no own code; the password
  check stays KDE's); can be revisited any time.
- **Gladsheim Desktop wallpaper = default for every new user** once it works in the VM (Markus's
  OK, 2026-12-15). KDE's own wallpaper settings stay available.
- **Runes goes into the image with the first engine build** (Markus 2026-12-15): themes pin → branch
  `runes`; the generators run in a separate build stage (their tools don't end up in the image);
  only the built parts are copied in. Estimated ~150–200 MB on disk, to be measured on the first build.
  All parts as built (all 36 pointer and window-border variants). **No monk chant** – the runes-level
  sound is now **`runes-horn`** (themes commit `288b311`; bronze lur until Markus picks cow horn / lur /
  hall horn on the review page – the id stays the same). Pin themes **`288b311` or later**.
- **Boot menu background switch – two files** (themes `8dc30f0`, black-box fix in the Runes GRUB
  themes): `gladsheim-grub-sync` copies `background-<bg>.jpg → background.jpg` **and**
  `terminal_box_c-<bg>.jpg → terminal_box_c.jpg`, and writes `background_color` into `custom.cfg`
  from the theme's `desktop-color` in `theme.txt` (as Gladsheim `542de5e` does today).
- **Login stays dark only** (Markus 2026-12-14) – no light variant, no switch.
- **General wish for start-up parts** (boot menu, boot splash, login, lock screen, splash): a theme
  switch for each where it works safely; where it doesn't, keep one fixed look per image for now –
  Markus can choose later.
- Boot splash rune ring uses the safe set in order Fehu, Uruz, Jera, Ansuz, Raidō, Kaunan,
  Gebo, Wunjo (checked on the review page preview).

## Decided 2026-12-14 (were open questions)

- **Top bar spacing:** the clock (Center) sits **exactly in the middle** of the screen; the gaps on
  its two sides may differ.
- **The two layouts are the two choices** (Markus 2026-12-14): GNOME-style (top bar + dock + corner
  bars) and KDE-style (bottom panel + slim top bar with Settings, Center, meters). More may come later.
- **Visibility switch per bar** in Gladsheim Settings – one for the **main panel** (top bar or
  bottom panel) and one for the **dock / our extension bars** (incl. the slim top bar and the corner
  bars): **Always shown · Hide when a window covers it · Always hidden** (slides in at the screen
  edge). KDE first: these are KDE's own panel visibility modes (Always visible / Dodge windows /
  Auto hide) – the switch only sets them. More modes may be added later (e.g. KDE's "Windows go below").
- **Corner bars move with the dock** (Markus 2026-12-14): one visibility setting for the whole bottom
  row. Touching the screen edge at **any** of the three spots (boot table, dock, terminal table)
  brings **all three** up together – no need to find the dock first. KDE first: build the bottom row
  as **one full-width KDE panel** (one auto-hide behaviour, so they can't get out of step) whose
  background is see-through between the three islands; the islands are drawn by our widgets / the
  Gladsheim Plasma style. Fallback if a full-width see-through panel doesn't work: three panels kept
  in step by a small script (ask first). Check in the VM.
- **Shut down / restart:** Gladsheim's power buttons always use the **fast way** (`gladsheim-power`,
  straight to systemd) – **no switch** in the panel. KDE's own menu entries keep KDE's slow path.
- **◀ ▶ arrows = only the active theme's own colours.** Every global theme has its colours; the
  arrows step through the colour schemes that the **active** theme brings (Gladsheim/Runes: the 9
  palettes + rainbow stop). Other colours = pick a different theme first (in the panel's theme
  choice). With a foreign theme that has one colour scheme the arrows have nothing to step to.
- **Bootc Image Switcher list:** only Markus's own images on `ghcr.io/markus-peter` (no Bluefin,
  no Fedora – other images by terminal). Image names come from the config shipped in the image,
  versions are read live from the registry; no separate catalogue file. Details in the app's README
  (`Markus-Peter/Linux-Apps`, `bootc-image-switcher/`).

## 6. Bootc Image Switcher – a standalone app (Markus 2026-12-13, app decision 2026-12-14)

Our own – KDE has nothing for pinning, locking or switching images (Discover only updates).
A **separate app**, kept apart from the shell so other builds can use it too; the boot table
(section 4) opens it. Its window shows the same content as the boot-panel sketch. Every button
runs the standard command; the desktop's password dialog asks for the admin password, and the
output is shown – no hidden logic.

- **Reusable:** nothing Gladsheim-specific is built in – registry and namespace
  (`ghcr.io/markus-peter`) and image names come from a small config file each build ships. It lists only images with the **same base** as the running one (label
  `org.gladsheim.base`, name to settle), so on a Fedora build Arch images never show and the other
  way round. Runs on any desktop with a polkit agent; colours follow the desktop's (KDE) colour scheme.

| Button | Command |
|---|---|
| Show images (cards: running, fallback, waiting update, pinned; version, channel, date, signed) | `rpm-ostree status` |
| Boot the other image next | `rpm-ostree rollback` (any index: `ostree admin set-default <n>` – verify on Fedora 45) |
| Keep 1 week as extra backup | `ostree admin pin <n>`; a timer of ours runs `ostree admin pin --unpin <n>` after 7 days |
| Lock | pin + make it the default + pause automatic updates |
| Remove | `ostree admin undeploy <n>` (confirmation; never the running image) |
| Check / update now | `rpm-ostree upgrade --check` / `rpm-ostree upgrade` |
| Switch image | `bootc switch <ref>`, chosen from dropdowns (System, Channel, Version) – no paste field |

- **Lock ends:** automatically once a newer image than the broken one has started fine – but
  Gladsheim **asks first**. While locked, a newer image shows as "ready – try it?".
- **Switch image = dropdowns, no paste field** (Markus 2026-12-13): System (every image of
  `ghcr.io/markus-peter` that can be switched to), Channel (dev / testing / stable), Version
  (latest + the permanent date tags). Arch-based builds (Starhaven) are never listed – a switch
  from Fedora isn't possible. **No catalogue file** (decided 2026-12-14): image names come from the
  shipped config; versions and channels are read live from the registry when the app opens and once
  a day. Every image also carries a label
  (e.g. `org.gladsheim.base=fedora`) as a second check. Switching still verifies the cosign
  signature and needs the admin password.
- **To check in the image:** that switching verifies the cosign signature (containers policy for
  `ghcr.io/markus-peter`); otherwise the switch would accept unsigned images.
- **Security** (discussed 2026-12-13 – "could this be a trap for a honeypot image?"): every
  action asks for the admin password every time (polkit `auth_admin`, nothing remembered, no
  "allow without asking" rule); only own, signed images are offered; the signature – not the
  name – is what counts. The real risk is a taken-over GitHub account, because CI signs images
  automatically: protect it with 2FA/passkey and require approval for the signing workflow
  (protected environment). That protects normal updates too.
- **Design canvas:** "Gladsheim KDE desktop – first throw" (artifact
  `46793bea-3696-40dc-819c-db7c6936aca7`) holds the sketches of all of the above – keep it for
  building the full Gladsheim Settings panel.
