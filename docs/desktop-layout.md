# Gladsheim-KDE desktop layout – the spec (Markus, 2026-12-13)

What the desktop should look like and do, collected in the "KDE shell extension project"
chat from Markus's DWG sketch (`Desktop_layout_KDE.dwg`, 16:9, 160 × 90 units) and his answers.
**Nothing here is built yet** – work starts after the Runes theme and its re-render are done.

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
| Our 5 extensions | top bar: Settings, Center, meters; dock: app table + terminal table at its two ends, pushed outwards as it grows | bottom panel: app table + terminal table beside the apps; Settings, Center, meters also present, with a "when does it show" setting like the dock (to confirm: separate hideable top bar) |

- **Workspaces:** KDE virtual desktops, 4 to start (already set at first login, one row),
  shown by KDE's Pager with numbers. Shape changed later through the Pager's own options.
- **Running apps:** KDE's Icons-only Task Manager. GNOME-style: panel "fit content, centred"
  (already so). KDE-style: flexible spacers on both sides so it grows from the centre (to do).
  Running apps are always shown in the dock.
- **Bar height:** the DWG is schematic. A height switch in Gladsheim Settings sets KDE's panel
  height (as `gladsheim-dock` does).
- **Gaps:** even, on every screen format – KDE flexible spacers. Open: equal gaps vs the clock
  exactly centred when the left and right groups differ in width.
- **Several monitors:** a switch in Gladsheim Settings; default: panels on all monitors.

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
  - **Look** switch (std1 Breeze / std2 carved / runes) plus per-part switches, text-colour
    switch (see `claude/kde-shell-handover-from-themes.md`);
  - **dark / light** toggle (applies KDE's light or dark colour scheme);
  - scenes, wallpaper sets (set-selection table), downloads, own pictures, Bing via KDE's
    Picture of the Day, day cycle (see `claude/runes-icon-theme.md`, "Planned: Gladsheim Settings");
  - **layout switch** (top / bottom), **window-button side** (KDE's own setting),
    **dock settings** (KDE panel height + visibility), **bar height**, **monitors** switch.
- Where a setting belongs to KDE, the control changes KDE's setting (or opens its System
  Settings page) – never a second copy.

## 2. Center (top bar, middle)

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
- The media player is removed completely (KDE's media controls stay in the tray).

## 3. System meters (top bar, right of centre)

- **Collapsed:** system settings (opens KDE System Settings) · CPU · GPU · RAM · CPU temperature ·
  GPU temperature · network (live traffic; connecting stays in the tray).
- **Panel:** the same values as real graphs over time, like COSMIC's system monitor (Markus
  sends a screenshot). Optional button to KDE's System Monitor app.
- **KDE first:** KDE's sensor service (ksystemstats) and its chart parts – no own measuring.
- **Sketches:** at least 3 options for the collapsed buttons (number, ring, mini graph, bar),
  dark and light, with a note field.
- **Check:** GPU usage and temperature on the TUXEDO (AMD) and the ROG (NVIDIA, needs NVIDIA's
  tools in the image) – real hardware, the VM has no real GPU.

## 4. App table (bottom, left of the running apps)

- **Collapsed:** the 3 most-used apps; they change by themselves with usage.
- **Panel:** the 20 most-used apps, so the start menu isn't needed for them.
- Running apps glow with the theme's task halo (`widgets/tasks.svg` of the Plasma style).
- Clicking a running app brings it forward (KDE task manager's own grouped-window behaviour).
- An app can be both most-used and pinned in the dock; the user unpins it from the dock if wanted.
- **KDE first:** KDE's usage statistics (the start menu's "Frequently used", respects KDE's
  history privacy setting) and KDE's task-manager data. Our own widget because KDE has none
  for "top 3 most used" in a panel – but all data and the look come from KDE and the theme.

## 5. Terminal table (bottom, right of the running apps)

- **Collapsed:** one button per terminal type (Terminal, Claude CLI, later more).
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

## Open questions

- Equal gaps vs clock exactly centred (top bar).
- KDE-style layout: separate hideable top bar with Settings, Center, meters – confirm.
- System-monitor screenshot from Markus.
