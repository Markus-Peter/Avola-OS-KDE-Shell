# Pulse (Avola Meters) – the widget (org.avola.meters)

**Name (Markus 2026-12-22): Pulse – Peek Under the Lovely System Engine.** Only the name people see changed
(widget name "Avola Pulse", tooltip, the panel); the id stays `org.avola.meters`, so layouts, `avola-applets`
and saved settings keep working. Mark: `PulseLogo.qml` (a heartbeat in a ring, drawn in the accent) – in the
bar where the System Settings button was (that one is now in the panel's header, next to the pin), and large
in the CPU card with PULSE in the accent and the tagline's five initials in the accent.
Layout v2.1: values stacked in each card (slimmer, more square cards, equally high side by side), the panel
≈ 36 grid units wide (32 until 2026-12-23 – the pin hid the tagline's last word), the CPU card always full width, the core list tighter.

Built 2026-12-15 (build 3). Spec: `docs/desktop-layout.md`, section 3; design canvas board "Meters".

- **Bar** (top bar, right of the Center): a settings button (opens KDE System Settings), then
  CPU · GPU · RAM · CPU ° · GPU ° · NET – a small label over each value, in one pill (Disk
  dropped, Markus 2026-12-19; the whole widget can be switched off: Avola settings → Desktop →
  In the bar, `avola-applets meters off`).
  GPU values only show when KDE's sensor service has a GPU (not in a VM). Click opens the panel.
- **Panel:** one card per resource (CPU, GPU, Memory, Network): a graph of the last two
  minutes (one sample a second) on a faint grid, the device name, value pills, "Details ›"
  (opens KDE's System Monitor). Disk and network draw two lines: read/download in the theme
  colour, write/upload in the text colour.
- **KDE first:** every value is a `Sensor` of KDE's sensor service
  (`import org.kde.ksysguard.sensors`, the same ids as KDE's System Monitor):
  `cpu/all/usage`, `cpu/all/averageTemperature` (fallback `cpu/cpu0/temperature`),
  `cpu/all/averageFrequency`, `gpu/gpu0/usage|temperature|usedVram|totalVram`,
  `memory/physical/usedPercent|used|total`, `disk/all/read|write|usedPercent`,
  `network/all/download|upload`. Device names: `/proc/cpuinfo`, `lspci`, `lsblk`, `ip route`.
- **Not yet:** the top process per resource (needs KDE's process model), other looks for the
  bar values (ring, mini graph, bar – canvas sketches), a light-mode check, real GPU values
  (TUXEDO/ROG hardware test).
- Test without Plasma: PySide6 + stub modules (see `docs/settings-widget.md`), plus a stub
  `org.kde.ksysguard.sensors` with a `Sensor` that returns random values.

## Fixed width in the bar (Markus 2026-12-16)

The pill grew and shrank with the numbers (NET 12 KB/s → 1.4 MB/s), which moved the whole bar.
Each column now has a fixed width – the widest text it can show (`100%`, `100°`,
`88.8 MB/s`, measured with `TextMetrics` in the value font), values centred in it. The
`Repeater` takes the column count, not the array, so the columns are no longer rebuilt every
second. Checked in the VM: width stayed 306 px from 368 B/s to 36.7 MB/s.

## The opened panel, version 2 (Markus 2026-12-22)

In the spirit of COSMIC's System Monitor, in the theme's colours, smaller: compact cards (≈ 5 grid units
high) – a graph on the left; name, device and value pills (the first in the accent) on the right; a last line
with the busiest app or a note and "Details ›" (KDE's System Monitor). A row that isn't full shares the whole width (Markus 2026-12-23: the layout has 6 columns, a card spans 6 / cards-per-row, the last ones 6 / what is left – 3 cards in 2 columns: the third spans both). Two columns, three when the panel is
pulled wider (Plasma 6 popups can be resized); more cards add rows.

- **Found by themselves:** every GPU KDE's sensor service has (`gpu/gpu0` … `gpu3`, `GpuSensors.qml` – shown
  when usage or temperature has a value; the ROG's RTX gets its own card, the VM shows none), the battery
  (`/sys/class/power_supply/BAT*`, read every 5 s while open), disk (`disk/all/read|write|usedPercent`, the
  system disk from `/sysroot`), network with its IPv4 address. Names: KDE's `gpu/gpuN/name`, else lspci's
  bracket part ("Radeon 880M / 890M", "GeForce RTX 5090 Laptop GPU").
- **Busiest app:** CPU and memory, from `ps` every 2 s while open – KDE's process list is not reachable from a
  widget without its private module. GPU and disk per app: not yet.
- **Core list:** "▸ 20 cores" in the CPU card (`cpu/all/cpuCount`) folds out every core, counted from 1, down
  the columns: a short bar, %, clock, and ° only where KDE reads a temperature per core (Ryzen: usually not).
  The CPU card then spans the whole width; the columns follow the width (any number of cores). The sensors of
  the cores (`CoreSensors.qml`) exist only while the list is open; the choice is kept (`coresOpen`).
- **Cost:** everything extra runs only while the panel is open (`root.expanded`).

## The pin (Markus 2026-12-22)

`Pin.qml` (copies in org.avola.center, org.avola.settings, org.avola.meters – keep them the same): top right
of the opened panel; KDE's own "keep open" switch (`PlasmoidItem.hideOnWindowDeactivate`, as in KDE's system
tray), kept in the widget's config (`pin`). Off: an outline in the text colour; on: lit in the theme's partner
colour (`avola-partner json`). Avola Center's close-when-the-mouse-leaves also waits while pinned. Not on the
bar, the dock or the side panels. The Terminal Table opens Yakuake, which has its own pin ("keep open") in its
title bar.

**Graphs across the whole card (Markus 2026-12-23):** no values column beside the graph any more – name and
device on the first line, the value pills in a row under it (they wrap on a narrow card), the graph across
the whole card below; a card's top part is 0.6 × its width high. The battery (no history) shows no graph.
