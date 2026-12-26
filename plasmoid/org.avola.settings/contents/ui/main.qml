// The Avola menu (Markus 2026-12-19) – always on the panel, next to the workspaces, in both
// layouts, no off switch: image switcher | log out, restart, shut down | Avola settings |
// do not disturb, caffeine, tiling. "Avola settings" opens the panel with everything for the
// desktop and the themes (the colours are switched in there – no ◀ ▶ in the bar any more).
// The image switcher (was the Avola Boot Table widget), the power buttons and the three
// toggles (were in Avola Center) moved here.
//
// KDE first (Markus, 2026-12-13): every control only runs an Avola command
// (avola-theme, avola-look, avola-layout, avola-dock,
// avola-buttons, avola-wallpaper, avola-system-look), and those
// only switch KDE's own settings – so everything also works from a terminal.
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    // The pin in the opened panel (Pin.qml): KDE's own "keep open" switch, kept in the config
    property bool pinned: Plasmoid.configuration.pin
    onPinnedChanged: if (Plasmoid.configuration.pin !== pinned) Plasmoid.configuration.pin = pinned
    hideOnWindowDeactivate: !pinned
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through avola-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))
    // Pill roundness (Settings → Panels): share of a full round end, 0 = square, 1 = round
    readonly property real pillRound: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))

    // Colours in the bar (Markus 2026-12-20, avola-partner): the buttons in the text colour, KDE's
    // accent or a partner colour (◀ ▶ in Avola settings → Desktop → Colours in the bar)
    property string iconMode: "text"
    property string iconHex: ""
    property var partnerInfo: ({})
    readonly property color buttonColour: iconMode === "accent" ? Kirigami.Theme.highlightColor
        : (iconMode === "partner" && iconHex) ? iconHex : Kirigami.Theme.textColor
    function refreshColours() {
        exec.run("avola-partner json", (code, out) => {
            let j = null;
            try { j = JSON.parse(out); } catch (e) { return; }
            root.partnerInfo = j;
            root.iconMode = j.icons || "text";
            root.iconHex = j.iconsColour || "";
        });
    }
    readonly property int colourStamp: Plasmoid.configuration.colourStamp || 0
    onColourStampChanged: refreshColours()
    // KDE's accent changed (any way, also in KDE's System Settings): the partner colours follow it,
    // and a halo in a partner colour is written again
    readonly property color accentNow: Kirigami.Theme.highlightColor
    onAccentNowChanged: accentTimer.restart()
    Timer { id: accentTimer; interval: 1500; onTriggered: root.exec.run("avola-partner refresh", () => root.refreshColours()) }

    Exec { id: execSource }
    readonly property var exec: execSource

    // Shell-quote one argument
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }

    // --- Palettes, shared by the bar's arrows and the panel ------------------------
    property var slugs: []          // palette slugs, default first
    property var names: ({})       // slug → short name
    property var accents: ({})     // slug → accent colour (from the theme's env file)
    // slug → {s, l, a} for presets named after their surface (Black, Dark grey, Grey): the swatch
    // shows the surface with a ring and a small accent heart (Supernova contract section 10)
    property var surfaces: ({})
    property string slug: ""
    property string mode: "dark"
    property bool applying: false
    property string error: ""

    function shortName(full) {
        let n = full.replace(/ (Dark|Light)$/, "");
        const rest = n.replace(/^Avola /, "");
        return rest.length ? rest : n;
    }

    function refreshPalettes() {
        exec.run("avola-theme list", (code, out) => {
            const order = [], map = {};
            out.split("\n").forEach(line => {
                const m = line.trim().match(/^(\S+)\s+(dark|light)\s+(.+)$/);
                if (!m || (m[1] in map)) return;
                order.push(m[1]);
                map[m[1]] = root.shortName(m[3]);
            });
            root.names = map;
            root.slugs = order;
            // Accent colours for the swatches: the active downloaded theme's presets
            // (avola-colours accents), else ACCENT= in each palette's env file
            exec.run("avola-colours accents 2>/dev/null; grep -H '^ACCENT=' /usr/share/avola/themes/env/*-dark.env 2>/dev/null", (c2, out2) => {
                const acc = {}, surf = {};
                out2.split("\n").forEach(l => {
                    let m = l.match(/^(\S+) (#[0-9A-Fa-f]{6})(?: surface (#[0-9A-Fa-f]{6}) (#[0-9A-Fa-f]{6}) (#[0-9A-Fa-f]{6}))?$/);
                    if (m) {
                        acc[m[1]] = m[2];
                        if (m[3]) surf[m[1]] = { s: m[3], l: m[4], a: m[5] };
                        return;
                    }
                    m = l.match(/\/([^\/]+)-dark\.env:ACCENT=['"]?(#?[0-9A-Fa-f]{6})/);
                    if (m && !(m[1] in acc)) acc[m[1]] = m[2].startsWith("#") ? m[2] : "#" + m[2];
                });
                root.accents = acc;
                root.surfaces = surf;
            });
            exec.run("avola-theme status", (c3, out3) => {
                const p = out3.trim().split(/\s+/);
                if (order.indexOf(p[0]) >= 0) root.slug = p[0];
                else if (order.length) root.slug = order[0];
                if (p[1] === "light" || p[1] === "dark") root.mode = p[1];
            });
        });
    }
    Component.onCompleted: { refreshPalettes(); refreshColours(); }

    // ◀ ▶ and the swatches: a short pause after the last click, then apply once
    function step(d) {
        if (!slugs.length) return;
        let i = slugs.indexOf(slug);
        i = (i + d + slugs.length) % slugs.length;
        slug = slugs[i];
        applyTimer.restart();
    }
    function choose(s, m) {
        if (s) slug = s;
        if (m) mode = m;
        applyTimer.restart();
    }
    Timer {
        id: applyTimer
        interval: 700
        onTriggered: {
            root.applying = true;
            root.error = "";
            root.exec.run("avola-theme set " + root.q(root.slug) + " " + root.mode, (code, out, err) => {
                root.applying = false;
                if (code !== 0) root.error = (err || out).trim().split("\n").pop();
                root.refreshed();
            });
        }
    }

    // Blocks reload their state when the panel opens or something was applied
    signal refreshed()
    onExpandedChanged: () => {
        if (!root.expanded) return;
        if (root.detachedOpen) {             // already open as a window: bring that to the front instead
            root.expanded = false;
            windowLoader.item.raise();
            windowLoader.item.requestActivate();
            return;
        }
        root.refreshed();
    }

    // Avola settings as its own window (Markus 2026-12-24): the same panel, in a normal window KWin moves, resizes
    // and tiles. Closing it puts it back into the menu; its size is kept in the widget's config.
    property bool detachedOpen: false
    function detach() {
        expanded = false;
        detachedOpen = true;
    }
    Loader {
        id: windowLoader
        active: root.detachedOpen
        sourceComponent: Window {
            id: win
            title: "Avola settings"
            readonly property real gu: Kirigami.Units.gridUnit
            width: Math.min(Plasmoid.configuration.windowWidth || gu * 74, Screen.desktopAvailableWidth)
            height: Math.min(Plasmoid.configuration.windowHeight || gu * 46, Screen.desktopAvailableHeight)
            minimumWidth: gu * 30
            minimumHeight: gu * 20
            visible: true
            onClosing: {
                if (visibility === Window.Windowed) {
                    Plasmoid.configuration.windowWidth = width;
                    Plasmoid.configuration.windowHeight = height;
                }
                Qt.callLater(() => root.detachedOpen = false);
            }
            Rectangle {                      // the desktop's own window colour
                anchors.fill: parent
                color: Kirigami.Theme.backgroundColor
                Panel { anchors.fill: parent; app: root; detached: true }
            }
        }
    }

    // No widget-wide tooltip: it covered the whole bar. Each button in Bar.qml has its own
    // short one; the Settings button shows the current colour (Markus 2026-12-17).
    toolTipMainText: ""
    toolTipSubText: ""
    // No palettes installed (clean Breeze image): say why ◀ ▶ do nothing
    readonly property string tipText: slug ? ((names[slug] || slug) + " · " + mode)
        : i18n("Breeze · %1 – no theme colours to step through", mode)

    // A screen plugged in or out (Markus 2026-12-25): with "Every screen" a new screen gets its bar and dock, and the
    // bars' length is worked out again. Only the main screen's menu does it; avola-layout does nothing on "Main screen"
    readonly property int screenCount: Qt.application.screens.length
    // The screen this menu's bar is on (0 = main screen): with bars "each its own" the switches mean this bar
    readonly property int barScreen: Plasmoid.containment && Plasmoid.containment.screen > 0 ? Plasmoid.containment.screen : 0
    onScreenCountChanged: screenTimer.restart()
    Timer {
        id: screenTimer
        interval: 3000                      // Plasma puts its own panels in order first
        onTriggered: if (!Plasmoid.containment || !(Plasmoid.containment.screen > 0))
            root.exec.run('[ "$(avola-layout screens status)" = every ] && avola-layout sync', () => {})
    }

    // --- Image switcher (Bootc Image Switcher, repo Markus-Peter/Linux-Apps) -------------------
    property bool imagesInstalled: true
    property bool imageReady: false        // newer image in the registry
    property bool imageWaiting: false      // an image is staged for the next start
    property string imageError: ""
    function checkImages() {
        exec.run("avola-boottable check", (code, out) => {
            let r = {};
            try { r = JSON.parse(out); } catch (e) { return; }
            root.imagesInstalled = !r.missing;
            root.imageReady = !!r.ready;
            root.imageWaiting = !!r.staged;
            root.imageError = r.error ? String(r.error) : "";
        });
    }
    Timer { interval: 3600 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.checkImages() }
    Timer { id: recheckImages; interval: 60 * 1000; onTriggered: root.checkImages() }
    // the left half of the free screen area (between the bars), with a small gap
    function openImages() {
        const c = Plasmoid.containment;
        const sg = c && c.screenGeometry && c.screenGeometry.width > 0 ? c.screenGeometry
                 : Qt.rect(Screen.virtualX, Screen.virtualY, Screen.width, Screen.height);
        const rr = c ? (c.availableRelativeScreenRect || c.availableScreenRect) : null;
        const ar = rr && rr.width > 0 ? rr : Qt.rect(0, 0, sg.width, sg.height);
        const gap = Kirigami.Units.largeSpacing;
        const x = Math.round(sg.x + ar.x + gap), y = Math.round(sg.y + ar.y + gap);
        // SLIDE, compact (Markus 2026-12-22): about 30 × 44 grid units under the Avola menu, never more
        // than the left half / the screen's height
        const gu = Kirigami.Units.gridUnit;
        const w = Math.round(Math.min(ar.width / 2 - 1.5 * gap, gu * 30));
        const h = Math.round(Math.min(ar.height - 2 * gap, gu * 44));
        exec.run(["avola-boottable open", x, y, w, h].join(" "), () => {});
        recheckImages.restart();
    }

    // --- Log out, restart, shut down: one click arms, a second within 4 s does it -------------
    property string armed: ""              // logout | reboot | off
    property string powerError: ""
    readonly property var powerNames: ({ "logout": i18n("Log out"), "reboot": i18n("Restart"), "off": i18n("Shut down") })
    Timer { id: disarm; interval: 4000; onTriggered: root.armed = "" }
    function press(action) {
        powerError = "";
        if (armed !== action) {
            armed = action;
            disarm.restart();
            return;
        }
        disarm.stop();
        armed = "";
        exec.run("avola-power " + action, (code, out, err) => {
            if (code !== 0) root.powerError = (err || out).trim().split("\n").pop();
        });
    }

    // --- Caffeine and tiling (Do not disturb is KDE's own switch, in DndButton.qml) ------------
    property bool caffeine: false
    // Caffeine's timer (Markus 2026-12-24): three times in minutes (15 min – 12 h, in quarter hours), and when it ends (0 = no end)
    readonly property var caffeineTimes: {
        const c = Plasmoid.configuration.caffeineMinutes || [], d = [120, 240, 480];
        return d.map((x, i) => { const m = parseInt(c[i]); return m >= 15 && m <= 720 ? m : x; });
    }
    function timeText(m) {                 // 15 min · 2 h · 1 h 30 min
        const h = Math.floor(m / 60), r = m % 60;
        return !h ? i18nc("minutes, short", "%1 min", r) : !r ? i18nc("hours, short", "%1 h", h)
             : i18nc("hours and minutes, short", "%1 h %2 min", h, r);
    }
    property real caffeineUntil: 0
    property int caffeineChoice: 0         // the minutes chosen last, for the tick in the menu
    readonly property string caffeineEnds: caffeine && caffeineUntil > 0
        ? new Date(caffeineUntil * 1000).toLocaleTimeString(Qt.locale(), Locale.ShortFormat) : ""
    function setCaffeineTime(i, m) {
        const c = caffeineTimes.slice(); c[i] = m;
        Plasmoid.configuration.caffeineMinutes = c.map(String);
    }
    function startCaffeine(minutes) {      // 0 = until switched off
        caffeine = true; caffeineChoice = minutes;
        caffeineUntil = minutes ? Math.floor(Date.now() / 1000) + minutes * 60 : 0;
        exec.run("avola-caffeine on" + (minutes ? " " + minutes : ""), () => refreshToggles());
    }
    property string tiling: "off"          // on | off | missing
    property bool calm: false              // animations off (avola-animations)
    function toggleCalm() {
        calm = !calm;
        exec.run("avola-animations " + (calm ? "off" : "on"), () => refreshToggles());
    }
    function refreshToggles() {
        exec.run("avola-caffeine status", (code, out) => root.caffeine = out.trim() === "on");
        exec.run("avola-caffeine until", (code, out) => root.caffeineUntil = parseInt(out) || 0);
        exec.run("avola-animations status", (code, out) => root.calm = out.trim() === "off");
        exec.run("avola-tiling status", (code, out) => {
            const v = out.trim();
            root.tiling = (v === "on" || v === "off") ? v : "missing";
        });
    }
    function toggleCaffeine() {
        if (!caffeine) { startCaffeine(0); return; }
        caffeine = false; caffeineUntil = 0;
        exec.run("avola-caffeine off", () => refreshToggles());
    }
    function toggleTiling() {
        if (tiling === "missing") return;
        tiling = tiling === "on" ? "off" : "on";
        exec.run("avola-tiling " + tiling, () => refreshToggles());
    }
    // caffeine can also end elsewhere (avola-caffeine off in a terminal)
    Timer { interval: 30 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refreshToggles() }

    preferredRepresentation: compactRepresentation
    compactRepresentation: Bar { app: root }
    fullRepresentation: Panel { app: root }
}
