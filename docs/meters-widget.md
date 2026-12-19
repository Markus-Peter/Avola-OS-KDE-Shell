# Avola Meters – the widget (org.avola.meters)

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
