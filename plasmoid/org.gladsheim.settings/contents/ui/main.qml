// The Avola menu (Markus 2026-12-19) – always on the panel, next to the workspaces, in both
// layouts, no off switch: image switcher | log out, restart, shut down | Avola settings |
// do not disturb, caffeine, tiling. "Avola settings" opens the panel with everything for the
// desktop and the themes (the colours are switched in there – no ◀ ▶ in the bar any more).
// The image switcher (was the Gladsheim Boot Table widget), the power buttons and the three
// toggles (were in Gladsheim Center) moved here.
//
// KDE first (Markus, 2026-12-13): every control only runs a Gladsheim command
// (gladsheim-theme, gladsheim-look, gladsheim-layout, gladsheim-dock,
// gladsheim-buttons, gladsheim-wallpaper, gladsheim-system-look), and those
// only switch KDE's own settings – so everything also works from a terminal.
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through gladsheim-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))
    // Pill roundness (Settings → Panels): share of a full round end, 0 = square, 1 = round
    readonly property real pillRound: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))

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
        const rest = n.replace(/^Gladsheim /, "");
        return rest.length ? rest : n;
    }

    function refreshPalettes() {
        exec.run("gladsheim-theme list", (code, out) => {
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
            // (gladsheim-colours accents), else ACCENT= in each palette's env file
            exec.run("gladsheim-colours accents 2>/dev/null; grep -H '^ACCENT=' /usr/share/gladsheim/themes/env/*-dark.env 2>/dev/null", (c2, out2) => {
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
            exec.run("gladsheim-theme status", (c3, out3) => {
                const p = out3.trim().split(/\s+/);
                if (order.indexOf(p[0]) >= 0) root.slug = p[0];
                else if (order.length) root.slug = order[0];
                if (p[1] === "light" || p[1] === "dark") root.mode = p[1];
            });
        });
    }
    Component.onCompleted: refreshPalettes()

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
            root.exec.run("gladsheim-theme set " + root.q(root.slug) + " " + root.mode, (code, out, err) => {
                root.applying = false;
                if (code !== 0) root.error = (err || out).trim().split("\n").pop();
                root.refreshed();
            });
        }
    }

    // Blocks reload their state when the panel opens or something was applied
    signal refreshed()
    onExpandedChanged: () => { if (root.expanded) root.refreshed(); }

    // No widget-wide tooltip: it covered the whole bar. Each button in Bar.qml has its own
    // short one; the Settings button shows the current colour (Markus 2026-12-17).
    toolTipMainText: ""
    toolTipSubText: ""
    // No palettes installed (clean Breeze image): say why ◀ ▶ do nothing
    readonly property string tipText: slug ? ((names[slug] || slug) + " · " + mode)
        : "Breeze · " + mode + " – no theme colours to step through"

    // --- Image switcher (Bootc Image Switcher, repo Markus-Peter/Linux-Apps) -------------------
    property bool imagesInstalled: true
    property bool imageReady: false        // newer image in the registry
    property bool imageWaiting: false      // an image is staged for the next start
    property string imageError: ""
    function checkImages() {
        exec.run("gladsheim-boottable check", (code, out) => {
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
        const w = Math.round(ar.width / 2 - 1.5 * gap), h = Math.round(ar.height - 2 * gap);
        exec.run(["gladsheim-boottable open", x, y, w, h].join(" "), () => {});
        recheckImages.restart();
    }

    // --- Log out, restart, shut down: one click arms, a second within 4 s does it -------------
    property string armed: ""              // logout | reboot | off
    property string powerError: ""
    readonly property var powerNames: ({ "logout": "Log out", "reboot": "Restart", "off": "Shut down" })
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
        exec.run("gladsheim-power " + action, (code, out, err) => {
            if (code !== 0) root.powerError = (err || out).trim().split("\n").pop();
        });
    }

    // --- Caffeine and tiling (Do not disturb is KDE's own switch, in DndButton.qml) ------------
    property bool caffeine: false
    property string tiling: "off"          // on | off | missing
    function refreshToggles() {
        exec.run("gladsheim-caffeine status", (code, out) => root.caffeine = out.trim() === "on");
        exec.run("gladsheim-tiling status", (code, out) => {
            const v = out.trim();
            root.tiling = (v === "on" || v === "off") ? v : "missing";
        });
    }
    function toggleCaffeine() {
        caffeine = !caffeine;
        exec.run("gladsheim-caffeine " + (caffeine ? "on" : "off"), () => refreshToggles());
    }
    function toggleTiling() {
        if (tiling === "missing") return;
        tiling = tiling === "on" ? "off" : "on";
        exec.run("gladsheim-tiling " + tiling, () => refreshToggles());
    }
    // caffeine can also end elsewhere (gladsheim-caffeine off in a terminal)
    Timer { interval: 30 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refreshToggles() }

    preferredRepresentation: compactRepresentation
    compactRepresentation: Bar { app: root }
    fullRepresentation: Panel { app: root }
}
