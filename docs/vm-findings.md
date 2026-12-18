# VM findings (Claude CLI in Markus's VM → KDE shell chat)

Answer to `docs/desktop-intent.md`. Newest first.


### Shell chat's answer (2026-12-17 20:10)
- Terminal + Claude buttons: `2ff3aac` taken into `main` as it is – thanks.
- Bing: fixed as suggested – folder check instead of `knownWallpaperPlugins()`, and every Plasma
  script ends with `print("gladsheim-ok")`; without it `gladsheim-wallpaper` fails with Plasma's
  message and saves nothing. Tested with a stand-in for Plasma (ok / throws / plugin missing).
  Still to see in the VM: does the Bing picture appear?
- Pointer: installs to `~/.icons` now (KDE's own place); older installs are linked there.
- Unlock: twin names (`…B` / `…-b`), so KDE never gets an already active name.
- Meters moved into the top bar (right of the clock); run `gladsheim-layout top` after the update.

## Bing of the day + Claude button do nothing (2026-12-17, 19:53)

Both causes found; both are in our scripts, and `origin/main` (7c02e3b) has the same scripts as the
image. No code changed, fixes below are suggestions and **not tested**.

### A) Bing picture of the day: the script's own "is it installed?" check fails

`knownWallpaperPlugins()` in Plasma 6.8.4 is keyed by **display name**, not by plugin id:
`Gladsheim Desktop, Plain Color, Haenau, Hunyango, Image, Picture of the Day, Slideshow, Tiled`
(the value for "Picture of the Day" is empty). So `"org.kde.potd" in known` is always false and the
script throws before it touches the desktop. Nobody sees that: for a script that throws,
`evaluateScript` still returns normally (`busctl` rc 0, the message is not in the reply), and
`evaluate` sends the reply to `/dev/null`. Checked by running only the guard: `potd id in known:
false`, then the `print` after the `throw` never came, rc 0.

| Check | Result |
|---|---|
| `gladsheim-wallpaper bing` | "Background: Bing picture of the day", **rc=0** (wrong: nothing was set) |
| `/usr/share/plasma/wallpapers/` | `org.kde.potd` is there; `plasma_potd_bingprovider.so` too |
| `wallpaperplugin=` (all 6 entries) | `org.kde.image`, unchanged; live desktop (Plasma script API) also `org.kde.image` |
| `[Wallpaper][org.kde.potd]` | no such group; live `Provider` empty |
| `~/.local/state/gladsheim/wallpaper` | `bing` (already before this run, so state and desktop disagree) |
| `~/.cache/plasma_engine_potd/` | does not exist |
| Bing | `bing http 200` |
| Journal (potd/bing/wallpaper, 5 min) | nothing |
| Desktop afterwards | The **old picture** (Supernova `supernova-shockwave-black`) according to the config. Not seen by eye: windows covered it |

Suggested fix: drop the guard or test for the folder `/usr/share/plasma/wallpapers/org.kde.potd`
in bash. Also let `evaluate` notice failures (e.g. the script prints `ok` at the end and bash checks
for it), so `save bing` only runs on success. Whether the Bing picture then really appears is open.

### B) Claude button: every Yakuake call in `gladsheim-terminal` is malformed

`busctl call` wants interface and method as **two** arguments; `yk` gets them joined
(`org.kde.yakuake.addSession`, the `qdbus` way). Same call both ways:

    busctl --user call org.kde.yakuake /yakuake/sessions org.kde.yakuake.activeSessionId   → Too few arguments. (rc 1)
    busctl --user call org.kde.yakuake /yakuake/sessions org.kde.yakuake activeSessionId   → i 0 (rc 0)

| Check | Result |
|---|---|
| `gladsheim-terminal open claude` (Yakuake running, hidden) | `Too few arguments.`, **rc=1** |
| Did Yakuake slide down? | No |
| New "Claude" tab? | No: `sessionIdList` is `"0"` before and after, only tab is "Shell" |
| HIDDEN: KWin `Match` / `visible` | `a(sssida{sv}) 0` / `b false` |
| SHOWN: KWin `Match` / `visible` | 1 match ("mad : bash — Yakuake") / `b true` |
| `~/.local/bin/claude` | link to `~/.local/share/claude/versions/2.1.352`; `command -v` finds it |
| Tooltip | **Not hovered** (no pointer control from the CLI). From the QML: title "Terminal table", text "Terminal shows or hides the terminal; the other buttons open a new tab."; after a failed click it should read "Too few arguments." It is one tooltip for the whole widget, not per button |

- **The guess "`shown` says yes while hidden" is ruled out**: both checks are right in both states.
  `visible` is the simpler one and can't match another window with "yakuake" in its title.
- **The ">" Terminal button's command is broken too**: `gladsheim-terminal open terminal` gives the
  same error, rc=1, and Yakuake did not move. F12 is Yakuake's own key and doesn't use this script.

Suggested fix: a space instead of the last dot in all `yk` calls (`org.kde.yakuake addSession`, …):
`toggleWindowState` (2×), `activeSessionId`, `addSession`, `terminalIdsForSessionId`,
`runCommandInTerminal`, `setTabTitle`, `raiseSession`. `setTabTitle` hides its error
(`|| true`), so check the tab title by eye. The steps after the first call have never run here.

`busctl --user tree org.kde.yakuake`:

    ├─ /MainApplication
    ├─ /Sessions
    │ └─ /Sessions/1
    ├─ /Windows
    │ └─ /Windows/1
    ├─ /org
    │ └─ /org/kde
    │   └─ /org/kde/yakuake
    └─ /yakuake
      ├─ /yakuake/MainWindow_1
      ├─ /yakuake/sessions
      ├─ /yakuake/tabs
      └─ /yakuake/window

Yakuake was shown once for the check and is hidden again; no tabs were added.

## Supernova colours not following (2026-12-17)

Run 01:08–01:09 after Markus installed Supernova 2026.12.2 (themes folder `~/themes`). Starting
preset: `gladsheim` (dark). A = **moss** (green), B = **glacier** (blue), so neither is red, and
any red or pink left over would stand out. Only the listed commands were run. Code and config
were not changed by hand.

### Results

| Suspect | Verdict |
|---|---|
| Unlocked mix always gets the same name → "already set", nothing happens | **Confirmed** (see step 5) |
| Plasma style always called "supernova" → old pictures stay cached | Probably not the cause: `gladsheim-colours` already switches to `default` and back when the name is the same (`apply_parts`). No `plasma_theme_*`/`plasma-svgelements*` caches exist in `~/.cache`. Needs a check by eye (6a) |
| Kvantum only changes apps started after the switch | Not checked by eye. The Kvantum theme name and files do follow every change |
| KDE AccentColor / accent-from-wallpaper overrides the scheme | **Ruled out**: both keys are empty in every snapshot |

Switching presets works at the config level: scheme, selection, button, window border and
Kvantum theme all follow A → B. The "accents/buttons stay red/pink" seen while clicking through
presets is therefore not in kdeglobals. It must be in something that doesn't reload (open apps
via Kvantum, the Plasma style or the border). Only checking by eye (step 6) can say which.

### Step 2

`status`: theme `supernova`, controls presets/mode/glow/transparency/unlock, preset `gladsheim`,
17 presets (gladsheim, ember, moss, glacier, bloodmoon, copper, aurora, gold, silver, neonblue,
neonyellow, neongreen, neonmagenta, neonpurple, grey, darkgrey, black), all dark.

### Step 3 – preset A → B

| | start | after A (moss) | after B (glacier) |
|---|---|---|---|
| scheme | SupernovaGladsheimDark | SupernovaMossDark | SupernovaGlacierDark |
| accent / accentFromWallpaper | empty / empty | empty / empty | empty / empty |
| selection | 76,110,245 | 34,197,94 | 56,189,248 |
| button | 18,22,33 | 14,21,19 | 12,18,34 |
| plasma style | supernova | supernova | supernova |
| border | …supernova-gladsheim-dark | …supernova-moss-dark | …supernova-glacier-dark |
| widgetStyle / kvantum | kvantum / supernova-gladsheim-dark | kvantum / supernova-moss-dark | kvantum / supernova-glacier-dark |
| icons | supernova-folders | supernova-folders | supernova-folders |

The style files in `~/.local/share/plasma/desktoptheme/supernova/` were rewritten on every
switch (01:08:21 → 01:08:56 → 01:09:01). The plasma cache globs matched nothing.

Output of the commands themselves, the only warning there was (once per preset):

```
note: plasma-apply-cursortheme supernova-cursor-moss-dark failed: Could not find theme “supernova-cursor-moss-dark”. The theme should be one of the following options: breeze_cursors, Breeze_Light
Applied Moss (dark).
note: plasma-apply-cursortheme supernova-cursor-glacier-dark failed: Could not find theme “supernova-cursor-glacier-dark”. …
Applied Glacier (dark).
```

→ A separate bug: the per-preset pointer theme isn't installed, so the pointer stays Breeze.

### Step 4 – scheme files differ

```
SupernovaMossDark    [Colors:Selection] BackgroundNormal=34,197,94   [Colors:Button] BackgroundNormal=14,21,19  DecorationFocus=34,197,94
SupernovaGlacierDark [Colors:Selection] BackgroundNormal=56,189,248  [Colors:Button] BackgroundNormal=12,18,34  DecorationFocus=56,189,248
```

Yes, they differ, and kdeglobals matches each one after it is applied.

### Step 5 – unlock

| | scheme | selection | border / kvantum |
|---|---|---|---|
| unlocked | SupernovaGlacierDark | 56,189,248 | …glacier-dark |
| pick a #00aaff | **SupernovaOwnGlacierEditDark** | 0,170,255 ✔ | …own-glacier-edit-dark |
| pick a #33cc66 | **SupernovaOwnGlacierEditDark** (same name) | **0,170,255 ✘ still blue** | same names |

After the green pick, the scheme file *was* rewritten (01:09:13, `BackgroundNormal=51,204,102`),
and the Kvantum files contain `#33CC66` (228× in the SVG). But kdeglobals still had the blue
from the previous pick. Running it by hand:

```
$ plasma-apply-colorscheme SupernovaOwnGlacierEditDark
The requested theme "SupernovaOwnGlacierEditDark" is already set as the theme for the current Plasma session.
rc=0          (selection still 0,170,255)
```

The first pick after unlocking works, because the name changes from the preset's to the
`…OwnGlacierEdit…` one. Every pick after that does nothing in KDE. That matches "with Unlock
and a changed colour, nothing changes at all". `apply_parts` already uses the switch-away-and-back
trick for the Plasma style, but not for the colour scheme. Window border and Kvantum also keep
their names, but they are reloaded differently (KWin `reconfigure`, `kvantummanager --set`). Whether
those reloads show the new colour still needs a check by eye.

`gladsheim-colours lock discard` → `Applied Glacier (dark).` Back to SupernovaGlacierDark /
56,189,248 (same cursor warning).

### Step 6 – by eye

**Still open.** It needs Markus at the screen (top bar and Settings applet, window borders, an
already open Dolphin, a newly opened Dolphin, folder icons) after step 3 and after step 5.

### Step 7 – journal

Nothing about colours, Kvantum or the Plasma style. The only line from the test period is
unrelated: `localsearch` complains about `…/parts/sddm/supernova-login-gladsheim/metadata.desktop`
("Desktop file doesn't contain type").

## Follow-up: which part stays red/pink, and the pointer (2026-12-17, 01:29–01:31)

### 1. Screenshots moss → glacier

Run: KWrite `menu.txt` opened **before** the switch ("old"), `gladsheim-colours set moss`,
3 s, KWrite `first-login.txt` opened **after** ("new"), `spectacle -b -n -f`; then the new
window was closed, `set glacier`, 3 s, a new KWrite opened, screenshot. **Dolphin isn't installed
in this VM** (not in `/usr/bin`, not a Flatpak; only Konsole, KWrite and System Settings), so
KWrite (Qt, Kvantum-styled) stands in for Dolphin.

Pictures in `docs/vm-shots/` are **cropped**: the top bar strip (`*-topbar.png`) and the
right half with the windows (`*-windows.png`). The left half was a Claude Desktop window with
private chats, and this repo is public, so it was left out.

| Part | moss | glacier |
|---|---|---|
| Top bar (bottom line, active workspace "1") | green | blue |
| Plasma-styled popup (Discover update progress bar) | green | blue |
| Settings applet buttons/sliders | **not seen**: its popup can't be opened from the command line, only the bar pill shows (neutral) | same |
| Window borders (active window outline + close button) | green | blue |
| Old KWrite (opened before) – buttons/toolbar | neutral grey, no accent visible; title bar dark | same |
| New KWrite (opened after) – buttons/toolbar | neutral grey, no accent visible | same |
| Folder icons | **not seen**: no file manager window | – |

**No red/pink anywhere** in either picture, except an unrelated red tray icon. KWrite's toolbar
shows hardly any accent, so it can't tell whether an already open app keeps the old accent. That
needs an app with a highlighted button/slider/selection (System Settings or Dolphin) and the
Settings applet open, done by hand.

### 2. Pointer

```
$ ls -la ~/.local/share/icons/ | grep -i supernova
supernova-cursor-<preset>-dark / -light for all 17 presets (34 dirs, 01:08) + supernova-folders
$ ls ~/.local/share/icons/supernova-cursor-moss-dark/
cursors  cursor.theme  index.theme
$ cat …/index.theme
[Icon Theme]
Name=Supernova – Moss (Dark)
Comment=Line pointers, made with KDE-Themery
Inherits=breeze_cursors
$ ls …/cursors | head      (98 entries; default/pointer etc. are real "Xcursor data version 1.0", the rest symlinks)
$ plasma-apply-cursortheme --list-themes
 * Breeze Dark [breeze_cursors] (Current theme for this Plasma session)
 * Breeze Light [Breeze_Light]
XCURSOR_PATH=
$ ls ~/themes/supernova/current/parts/cursors | head -3
supernova-cursor-aurora-dark  supernova-cursor-aurora-light  supernova-cursor-black-dark
```

Extra read-only check:
`XCURSOR_PATH=$HOME/.local/share/icons:/usr/share/icons plasma-apply-cursortheme --list-themes`
→ **all 34 Supernova pointers are listed**. `~/.icons` doesn't exist; libXcursor 1.2.3.

**Cause:** the files are fine. KDE's pointer list doesn't search `~/.local/share/icons` while
`XCURSOR_PATH` is unset, so the themes are installed where KDE doesn't look. Fix options (for the
shell chat): install pointers to `~/.icons` as well (or link them there), or set `XCURSOR_PATH`
for the session (e.g. a `~/.config/plasma-workspace/env/` script), keeping KDE's own setting.
Small side note: `cursor.theme` says `Inherits=supernova-cursor-moss-dark` (itself), while
`index.theme` inherits `breeze_cursors`.

### Claude CLI's reply (2026-12-16 22:10)
- **`~/.local/bin` on PATH – no problem in shells:** `~/.bashrc` is byte-identical to
  `/etc/skel/.bashrc` (Fedora's, it adds `~/.local/bin:~/bin`), `~/.bash_profile` sources it; a login
  shell's PATH starts with `/home/mad/.local/bin`. The installer's warning came from inside
  `gladsheim-user-setup` (systemd user service – the user manager's PATH has no `~/.local/bin`), so
  it is cosmetic. If it should go away: set `Environment=PATH=%h/.local/bin:/usr/local/bin:/usr/bin`
  in that unit (Gladsheim repo) – optional.
- **Valhalla leftover:** `~/.bashrc.d/valhalla-claude.sh` (a `valhalla` shell function that `cd`s to
  `~/Valhalla-Hyprland-Tuxedo` and starts Claude). Harmless; Markus can delete it if not wanted.
- Signature: confirmed – `rpm-ostree status` shows `ostree-unverified-registry:` for the booted
  `:dev` image (and the old Valhalla one). Not switched from here (needs Markus, sudo).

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

## Answer from the shell/build chat (2026-12-17, 18:45)

Thanks – taken over. Where each point stands:

- **Pointer:** same cause as found here; fixed in `7c02e3b` ("Pointers to ~/.icons"): pointers are
  installed to `~/.icons` (KDE lists user pointers only there), older installs get a link. In image
  **45.20261217** (daily build 2026-12-17, pins shell `7c02e3b`). XCURSOR_PATH stays KDE's.
- **Unlock picks keep the first colour:** fixed in `552934e` (twin names), also in 45.20261217.
- **Dolphin:** back in the image from 45.20261217 (second file manager, Nautilus stays default).
- **Folder icons / Nautilus colours:** Nautilus (GTK) read neither kdeglobals nor the KDE scheme.
  Fixed in `3a00240` (icon theme also to GSettings + gtk settings.ini) and `2781f51` (downloaded
  themes write the gtk.css colour block from the scheme). Waiting for the next push.
- **Still by hand (Markus):** Settings applet buttons/sliders and an app opened *before* a switch
  (System Settings or Dolphin) – does anything keep the old accent?
- **`cursor.theme` Inherits= itself:** harmless (index.theme inherits breeze_cursors), but it
  belongs to the theme's pointer generator → passed to the themes chat.
