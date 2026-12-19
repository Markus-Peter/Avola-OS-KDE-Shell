# Gladsheim Boot Table

`plasmoid/org.gladsheim.boottable` – one button. Top layout: its own small panel in the
bottom-left corner (mirrors the terminal table, same hiding as the dock). Bottom layout: in
the panel after the workspaces.

- **Click:** `gladsheim-boottable open X Y W H` – writes a **KWin window rule** (KDE's own
  setting, "Gladsheim boot table" in System Settings → Window Rules; position and size
  *apply initially*, so the window can still be moved) for the left half of the free screen
  area, then starts the **Bootc Image Switcher** (`Markus-Peter/Linux-Apps`) with `kstart`.
  The app keeps one window; a second click brings it to the front.
- **Dot** (highlight colour): a newer image is ready on the running channel, or one is already
  waiting for the next start. `gladsheim-boottable check` → the app's
  `backend check 21600` (registry asked at most every 6 h; checked hourly, and a minute after
  the window was opened).
- Without the app installed the icon is dimmed and the tooltip says so.
- The button is the widget's `fullRepresentation` (`preferredRepresentation: fullRepresentation`):
  with only a `compactRepresentation` Plasma 6.8 created no item and the slot stayed empty
  (VM, 2026-12-16 – see `vm-findings.md`).
- When the check itself fails (the app's JSON has `error`, e.g. "the running image is not one
  of the configured images" after `bootc switch` to an image the app doesn't list) the tooltip
  says "Could not check for updates: …" instead of looking up to date (2026-12-16).
- Everything else (cards, lock, keep, update, switch, passwords) is the app's job – see its
  README in Linux-Apps.

**To check in the VM:** the window really lands on the left half (Plasma 6 property
`availableRelativeScreenRect` of the panel's containment; falls back to the whole screen), the
dot after `rpm-ostree upgrade` has staged something.

## 2026-12-19: part of the Avola menu
The button now lives in the Avola menu (`org.gladsheim.settings`, `docs/avola-menu.md`), right
after the workspaces; the layouts no longer place this widget. `gladsheim-boottable` is unchanged.
