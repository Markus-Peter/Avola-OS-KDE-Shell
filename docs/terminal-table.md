# Avola Terminal Table

`plasmoid/org.avola.terminaltable` + `bin/avola-terminal`. In the top bar right of the
centre in both layouts (swapped with the system meters, Markus 2026-12-15), so Yakuake drops down
right under the button. Without the
widget installed the layouts fall back to plain launchers (Konsole, Claude CLI tab).

**KDE first:** the terminal is **Yakuake** (KDE's drop-down terminal, an rpm in the image).
Width, place, height, hiding on focus loss, tabs, the "+" button, F12, the pin button in its
title bar ("keep open") are all Yakuake's own settings (Yakuake → Configure). `avola-terminal
defaults` writes starting values **once** (Width 50 %, Position 100 = right, Height 50 %,
KeepOpen off, no tray icon, no first-run dialog) – later changes in Yakuake stay.

| Button | Shown when | Does |
|---|---|---|
| Terminal | always | Yakuake shown ↔ hidden (`toggleWindowState`) |
| Claude | always (the tab explains if Claude Code isn't installed yet) | new tab running `/usr/libexec/avola-claude-tab` (always a NEW Claude session; earlier chats: `claude --continue` / `--resume`) |
| Claude (local) | LM Studio's `lms` found | new tab, Claude Code against LM Studio's server (`ANTHROPIC_BASE_URL=http://localhost:1234`, LM Studio ≥ 0.4.1) |
| Local AI chat | `lms` found | new tab running `lms chat` |

New tabs (Markus 2026-12-22, no Yakuake D-Bus warning): a note `$XDG_RUNTIME_DIR/avola-terminal-tab` ("<time> <type>") → `addSession` → `setTabTitle` → `raiseSession`; the new tab's bash (parent = yakuake) takes the note in `/etc/profile.d/avola-terminal-tab.sh` and, when it is ≤ 20 s old, runs `avola-terminal command <type>` once. Yakuake warns once per start about `runCommandInTerminal`, which is no longer used. Before: (Yakuake's
D-Bus API, `org.kde.yakuake`), then the window is shown if it isn't. Yakuake has no "is the
window open?" call; we ask KWin's window search (`/WindowsRunner`, the one KRunner uses) – a
hidden Yakuake has no window there.

**Known limits:** Yakuake always slides from the **top** (bug 150631, open since 2007), so the
terminal comes down over the top-right quarter, not up from the corner. Height by dragging isn't
Yakuake's – it has "Increase/Decrease Window Height" shortcuts and the height setting.

**To check in the VM:** the window-search check (shown/hidden), that clicking the panel button
while Yakuake is open doesn't first retract it (focus loss) and then reopen it, the right-half
place under the top bar, and a fresh start (first click) opening with the Claude tab.

## Fixed 2026-12-16 (VM)

The buttons were invisible (an empty 24 px slot): with only a `compactRepresentation`, Plasma 6.8
created no item. The buttons are now the `fullRepresentation`, shown in the panel
(`preferredRepresentation: fullRepresentation`). See `vm-findings.md`.

## Buttons in the bar-icon colour (Markus 2026-12-21)
The buttons are Avola's own line icons (`Glyph.qml`, a copy of the Avola menu's plus terminal / code /
server / chat) in the colour chosen under Avola settings → Desktop → Colours in the bar (text colour,
accent or partner – `avola-partner json`), no longer the icon theme's coloured pictures. avola-partner
writes the widget's `colourStamp` when the colour changes, so it reloads at once.
