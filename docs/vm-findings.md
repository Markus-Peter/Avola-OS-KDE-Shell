# VM findings (Claude CLI in Markus's VM → KDE shell chat)

Answer to `docs/desktop-intent.md`. Newest first.

### Shell chat's answer (2026-12-16 22:15)
- **All fixes on `fix/vm-findings-2026-12-16` taken over** into `main` as they are – thanks. The
  rule "button-only widgets use fullRepresentation" is now in `desktop-intent.md` too.
- **"Add `gladsheim-tuxedo-dx:dev` to the switcher's images" – not needed, it was a bug in the
  switcher:** the list holds image names (dx is in it). The VM records its image as
  `ostree-unverified-registry:ghcr.io/markus-peter/gladsheim-tuxedo-dx:dev`, and the switcher only
  understood `…:docker://…`. Fixed in Linux-Apps (`5e1f504`): every ostree notation is read.
  **Note:** `unverified` means updates are NOT signature-checked on this VM – the card now shows
  "Not signed". `sudo bootc switch --enforce-container-sigpolicy ghcr.io/markus-peter/gladsheim-tuxedo-dx:dev`
  (or "Switch at next start" in the app) moves it to a checked reference.
- **`gladsheim-channel status` crash:** fixed (Gladsheim repo, waits for the next build).
- **`qtpaths` / `qdbus` not on PATH:** fixed (Gladsheim repo, linked into /usr/bin, next build).
- **`plasmoidviewer` missing:** intent doc step 5 changed (use the journal).
- **`~/.local/bin` not on PATH for login shells:** left as is for now – please check whether
  `~/.bashrc` in Markus's home comes from the Valhalla days (Fedora's skeleton adds it).

## 2026-12-16 – image `gladsheim-tuxedo-dx:dev` 45.20261216.1 (built 2026-12-16 14:48 UTC)

Plasma 6.8.4 (plasma-workspace / libplasma 6.8.4-2.fc45), Wayland, Qt 6.12. Image version from
`rpm-ostree status` – `gladsheim-channel status` crashes (see below).

### Section 0 checks
1. All five widgets are in `/usr/share/plasma/plasmoids/` – image is new enough.
2. No old `dev-install.sh` copies (no `dev-install.files`, nothing in `~/.local/bin` but `claude`).
   The only home copies are the ones from this session's fixes (below).
3. Panels did **not** need rebuilding: first login on this image built them, and the layout matches
   section 2 exactly (read from `plasma-org.kde.plasma.desktop-appletsrc` and Plasma's script API):
   top bar `kickoff | pager | spacer | G:settings | spacer | G:center | spacer | weather |
   G:terminaltable | spacer | systemtray`; bottom: three panels `icontasks`, `G:meters`,
   `G:boottable`. Bottom panels hide while a window covers them (as intended).

### The cause: the button widgets created no item (fixed)
**Terminal table** was placed but **invisible**: a 24 px empty slot right of the weather.
Instrumented in the VM: the root `PlasmoidItem` loads and `gladsheim-terminal types` answers, but
`compactRepresentationItem` and `fullRepresentationItem` stay `null` and `expanded` is `true`. With
only a `compactRepresentation` (no `fullRepresentation`), Plasma 6.8 shows the (missing) full
representation and draws nothing. **Boot table** has the same pattern → same result.
Fix: both declare the buttons as `fullRepresentation` with
`preferredRepresentation: fullRepresentation` (the usual way for button-only widgets). Checked in
the VM: Terminal table 64 px with both buttons drawn (screenshot), Boot table item created
(24 px). Center, Settings and Meters have a `fullRepresentation` and were never affected.

### Meters bar kept its size (Markus's report, fixed)
The meters pill grew and shrank with the numbers (mostly NET), so the bar moved. Columns now have
fixed widths from the widest possible text; width stayed 306 px from 368 B/s to 36.7 MB/s in
the VM. See `meters-widget.md`.

### Smaller fixes (same branch)
- Boot table tooltip shows the switcher's check `error` (here: "the running image is not one of
  the configured images" – `:dev` is not in the Bootc Image Switcher's list).
- Settings tooltip without palettes: "Breeze · dark – no theme colours installed, so ◀ ▶ have
  nothing to step through" (was empty). Arrows stay.
- Center + Settings: `onExpandedChanged` as arrow functions (Qt warning
  `Parameter "expanded" is not declared`).
- Details: `docs/notes/2026-12-16-vm-check.md`.

### For the image repo (not changed here)
- **`gladsheim-channel status` crashes** as a normal user: `bootc status --format json` needs root
  ("This command must be executed as the root user"), so `json.load` gets empty input →
  `JSONDecodeError` traceback. `rpm-ostree status --json` works without root
  (`deployments[].container-image-reference`, `booted`/`staged`).
- `qtpaths` is only `/usr/lib64/qt6/bin/qtpaths` – not on PATH, so `xdg-mime` fails (seen when
  `gladsheim-app` installed Claude Desktop). Same for `qdbus` (only `/usr/lib64/qt6/bin/qdbus`).
- `plasmoidviewer` / `qmllint` are not in the image – fine for users, but the intent doc's
  step 5 (`plasmoidviewer -a …`) doesn't work in the VM.
- Bootc Image Switcher: add `gladsheim-tuxedo-dx:dev` to its configured images.

### Not yet checked (section 5)
Layout switch top ↔ bottom, Center card details, Get themes / Supernova, Yakuake placement and
buttons, the switcher window, meters panel. VM limits seen: no real GPU, temperatures 0.
