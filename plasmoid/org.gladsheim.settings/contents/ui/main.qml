// Gladsheim Settings – in the top bar: ◀ Settings ▶. The arrows step through the
// theme colours (palettes) of the active theme; "Settings" opens the panel on
// the left half of the screen with everything for the desktop and the themes.
//
// KDE first (Markus, 2026-12-13): every control only runs a Gladsheim command
// (gladsheim-theme, gladsheim-look, gladsheim-layout, gladsheim-dock,
// gladsheim-buttons, gladsheim-wallpaper, gladsheim-system-look), and those
// only switch KDE's own settings – so everything also works from a terminal.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through gladsheim-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))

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

    preferredRepresentation: compactRepresentation
    compactRepresentation: Bar { app: root }
    fullRepresentation: Panel { app: root }
}
