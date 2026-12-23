// World clock (Markus 2026-12-21): three ways to see up to 8 places, two colour styles.
//   V1 Orbit   – a 24-hour dial (noon on top) with your daylight as a slice; the places float
//                around it in round bubbles, each with a line to its time.
//   V2 Map     – the world in theme colours with the real night shadow; bubbles above and below
//                the map, each with a line to the city's real position.
//   V3 Watches – an analog watch per place, each with a small 24-hour day dial.
//   Soft – land, dials and bubbles tinted in the accent, your place in a warm partner colour.
//   Glow – fine bright lines and glowing dots, your place in a second partner with a halo.
// Your own place (the computer's time zone) is always marked; places with the same time share a
// bubble (V1, V2). The header holds V1 · V2 · V3, Soft · Glow, + (add) and ✎ (remove).
// Places: the widget setting worldClocks ("name|country|lat|lon|time zone", old entries were time
// zones) AND ~/.local/state/avola/world-clocks.json (restored when the widget comes back empty);
// avola-layout carries the settings over when it rebuilds the bars.
// Cities: Natural Earth populated places (code/cities.js), land: Natural Earth 1:110m (code/world.js).
// Cost: everything is redrawn once a minute, only while the card is open.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "../code/sun.js" as Sun
import "../code/cities.js" as Cities
import "world"

ColumnLayout {
    id: wc
    property var app
    property var card
    spacing: Kirigami.Units.smallSpacing

    readonly property int maxPlaces: 8
    readonly property int view: Math.max(1, Math.min(3, Plasmoid.configuration.worldView || 1))
    readonly property string style: Plasmoid.configuration.worldStyle === "glow" ? "glow" : "soft"
    property bool adding: false
    property bool editing: false

    // ---- places ----------------------------------------------------------------------------
    readonly property var entries: Plasmoid.configuration.worldClocks || []
    function parse(e) {
        const p = String(e).split("|");
        if (p.length >= 5) return { name: p[0], country: p[1], lat: +p[2], lon: +p[3], zone: p[4] };
        // an old entry: just a time zone – take its city from the list
        const z = String(e), city = z.split("/").pop().replace(/_/g, " ");
        const hit = Cities.CITIES.find(c => c.split("|")[4] === z && c.split("|")[0] === city)
                 || Cities.CITIES.find(c => c.split("|")[4] === z);
        if (hit) { const q = hit.split("|"); return { name: city, country: q[1], lat: +q[2], lon: +q[3], zone: z }; }
        return { name: city, country: "", lat: 0, lon: 0, zone: z };
    }
    readonly property var places: entries.map(parse)

    // ---- time ------------------------------------------------------------------------------
    property var lookZones: []                           // zones of search results (for "+2 h")
    P5Support.DataSource {
        id: time
        engine: "time"
        connectedSources: wc.places.map(p => p.zone).concat(wc.lookZones, ["Local"])
        interval: 60000
        intervalAlignment: P5Support.Types.AlignToMinute
    }
    readonly property string localZone: (time.data["Local"] || {})["Timezone"] || ""
    // the minute – everything below follows it, not the clock's seconds
    readonly property real minuteMs: wc.app ? Math.floor(wc.app.now.getTime() / 60000) * 60000 : 0
    readonly property var minute: new Date(minuteMs)
    readonly property int hereOffset: -wc.minute.getTimezoneOffset()
    function offsetOf(z) { const d = time.data[z]; return d && d["Offset"] !== undefined ? Math.round(d["Offset"] / 60) : null; }
    function hhmm(m) { const h = Math.floor(m / 60), mm = m % 60; return (h < 10 ? "0" : "") + h + ":" + (mm < 10 ? "0" : "") + mm; }
    function diffText(off) {
        const d = (off - wc.hereOffset) / 60;
        if (d === 0) return "";
        const a = Math.abs(d);
        return (d > 0 ? "+" : "−") + (Number.isInteger(a) ? a : a.toFixed(1)) + " h";
    }

    // one item per place, ready to draw
    readonly property var items: {
        const out = [], now = wc.minute;
        const utcMin = now.getUTCHours() * 60 + now.getUTCMinutes();
        const hereDay = Math.floor((now.getTime() + wc.hereOffset * 60000) / 86400000);
        const anyLocal = wc.places.some(p => p.zone === wc.localZone);
        wc.places.forEach((p, i) => {
            const off = offsetOf(p.zone);
            if (off === null) return;
            const min = ((utcMin + off) % 1440 + 1440) % 1440;
            const dayN = Math.floor((now.getTime() + off * 60000) / 86400000) - hereDay;
            const here = anyLocal ? p.zone === wc.localZone : off === wc.hereOffset;
            out.push({ index: i, name: p.name, country: p.country, lat: p.lat, lon: p.lon, zone: p.zone,
                       off: off, min: min, time: hhmm(min), here: here,
                       day: Sun.isDay(p.lat, p.lon, now),
                       daylight: Sun.daylight(p.lat, p.lon, now, off),
                       note: here ? i18n("here") : (dayN > 0 ? i18n("%1 · tmrw", diffText(off)) : dayN < 0 ? i18n("%1 · yday", diffText(off)) : diffText(off)) || i18n("same time") });
        });
        // your place first, then by time difference
        return out.sort((a, b) => (b.here - a.here) || (a.off - b.off));
    }
    // places with the same time share a bubble (V1, V2)
    readonly property var groups: {
        const by = {}, order = [];
        for (const it of wc.items) {
            const k = String(it.off);
            if (!by[k]) { by[k] = { off: it.off, min: it.min, time: it.time, here: false, note: it.note, members: [] }; order.push(k); }
            by[k].members.push(it);
            if (it.here) { by[k].here = true; by[k].note = i18n("here"); }
        }
        return order.map(k => by[k]);
    }
    // while removing places, every place gets its own bubble (so each has its own ×)
    readonly property var shownGroups: wc.editing
        ? wc.items.map(it => ({ off: it.off, min: it.min, time: it.time, here: it.here, note: it.note, members: [it] }))
        : wc.groups
    // your own daylight (V1's slice): your place, else your time zone's city
    readonly property var hereDaylight: {
        const h = wc.items.find(it => it.here);
        if (h) return h.daylight;
        const c = wc.localZone ? Cities.CITIES.find(x => x.split("|")[4] === wc.localZone) : null;
        if (c) { const q = c.split("|"); return Sun.daylight(+q[2], +q[3], wc.minute, wc.hereOffset); }
        return null;
    }

    // ---- colours: the accent, a warm partner (Soft) and a second partner (Glow) -------------
    readonly property color accent: Kirigami.Theme.highlightColor
    readonly property color ink: Kirigami.Theme.textColor
    property color themePartner: "transparent"           // avola-partner: the theme's own / opposite
    readonly property real hue: accent.hslHue < 0 ? 0.55 : accent.hslHue
    readonly property color softPartner: themePartner.a > 0 ? themePartner : Qt.hsla((hue + 0.5) % 1, 0.72, 0.6, 1)
    // a second partner 60° away on the colour wheel – towards the warmer side for green accents
    readonly property color glowPartner: Qt.hsla((hue + (hue > 0.15 && hue < 0.45 ? 5 / 6 : 1 / 6)) % 1, 0.7, 0.7, 1)
    readonly property var pal: {
        const a = wc.accent, glow = wc.style === "glow";
        const P = glow ? wc.glowPartner : wc.softPartner;
        const A = (c, x) => Qt.rgba(c.r, c.g, c.b, x);
        return {
            glow: glow, accent: a, ink: wc.ink, own: P,
            land: A(a, glow ? 0.10 : 0.20), coast: A(a, glow ? 0.75 : 0.55), sea: A(glow ? P : a, glow ? 0.05 : 0.06),
            night: glow ? 0.55 : 0.5,
            ring: A(a, glow ? 0.8 : 0.6), wedge: A(a, glow ? 0.25 : 0.32), nightArc: glow ? A(P, 0.10) : A(a, 0),
            bubble: Qt.tint(Qt.rgba(0.12, 0.13, 0.15, 0.96), A(glow ? P : a, glow ? 0.08 : 0.14)),
            bubbleRing: A(a, glow ? 0.7 : 0.55), line: A(a, glow ? 0.65 : 0.6), ownLine: A(P, 0.9),
            dot: a, face: Qt.tint(Qt.rgba(0.12, 0.13, 0.15, 1), A(glow ? P : a, glow ? 0.05 : 0.14)),
            dim: A(wc.ink, 0.6)
        };
    }
    function refreshPartner() {
        if (!wc.app) return;
        wc.app.exec.run("avola-partner json", (code, out) => {
            try {
                const j = JSON.parse(out), ps = j.partners || [];
                const p = ps.find(x => x.key === "theme") || ps.find(x => x.key === "opposite");
                if (p) wc.themePartner = p.colour;
            } catch (e) {}
        });
    }
    onAccentChanged: Qt.callLater(refreshPartner)

    // ---- keep the places (widget setting + a small file) ------------------------------------
    readonly property string keepFile: "${XDG_STATE_HOME:-$HOME/.local/state}/avola/world-clocks.json"
    function setEntries(list) {
        Plasmoid.configuration.worldClocks = list;
        if (wc.app) wc.app.exec.run("mkdir -p \"$(dirname " + keepFile + ")\" && printf '%s\\n' "
                                    + wc.app.q(JSON.stringify(list)) + " > " + keepFile);
    }
    function restoreEntries() {
        if (wc.entries.length || !wc.app) return;
        wc.app.exec.run("cat " + keepFile + " 2>/dev/null", (code, out) => {
            try {
                const list = JSON.parse(out);
                if (Array.isArray(list) && list.length && wc.entries.length === 0)
                    Plasmoid.configuration.worldClocks = list.filter(z => typeof z === "string").slice(0, wc.maxPlaces);
            } catch (e) {}
        });
    }
    onAppChanged: { restoreEntries(); refreshPartner(); }
    Component.onCompleted: { restoreEntries(); refreshPartner(); }
    function addCity(c) {                                 // c = "name|country|lat|lon|zone"
        const p = c.split("|");
        if (!wc.places.some(x => x.name === p[0] && x.zone === p[4]) && wc.entries.length < wc.maxPlaces)
            setEntries(wc.entries.concat([c]));
        wc.adding = false;
        if (wc.app) wc.app.keepOpen = false;
    }
    function removeAt(i) {
        const list = wc.entries.slice();
        list.splice(i, 1);
        setEntries(list);
        if (!list.length) wc.editing = false;
    }

    // ---- header: V1 · V2 · V3 | Soft · Glow | + | ✎ ------------------------------------------
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        Item { Layout.fillWidth: true }
        Segments {
            model: ["V1", "V2", "V3"]
            tips: [i18n("Orbit – a 24-hour dial with the places around it"), i18n("Map – the world with the real night shadow"), i18n("Watches – a watch for each place")]
            current: wc.view - 1
            accent: wc.accent
            onPicked: (i) => Plasmoid.configuration.worldView = i + 1
        }
        Segments {
            model: [i18n("Soft"), i18n("Glow")]
            tips: [i18n("Soft – tinted in the accent"), i18n("Glow – fine bright lines and glowing dots")]
            current: wc.style === "glow" ? 1 : 0
            accent: wc.accent
            onPicked: (i) => Plasmoid.configuration.worldStyle = i === 1 ? "glow" : "soft"
        }
        RoundToggle {
            glyph: "+"
            tip: wc.entries.length >= wc.maxPlaces ? i18n("Up to %1 places", wc.maxPlaces) : i18n("Add a place")
            enabled: wc.entries.length < wc.maxPlaces
            on: wc.adding
            accent: wc.accent
            onClicked: { wc.adding = !wc.adding; wc.editing = false; if (wc.adding) { search.text = ""; search.forceActiveFocus(); } }
        }
        RoundToggle {
            glyph: "✎"
            tip: wc.editing ? i18n("Done") : i18n("Remove places")
            enabled: wc.entries.length > 0
            on: wc.editing
            accent: wc.accent
            onClicked: { wc.editing = !wc.editing; wc.adding = false; }
        }
    }

    // ---- adding: type a city, pick it ---------------------------------------------------------
    PlasmaComponents.TextField {
        id: search
        visible: wc.adding
        Layout.fillWidth: true
        placeholderText: i18n("City, e.g. Chiang Mai")
        onActiveFocusChanged: if (wc.app) wc.app.keepOpen = activeFocus
        Keys.onEscapePressed: { wc.adding = false; if (wc.app) wc.app.keepOpen = false; }
        onAccepted: if (wc.found.length) wc.addCity(wc.found[0])
    }
    readonly property var found: {
        if (!wc.adding || search.text.trim().length < 2) return [];
        const q = search.text.trim().toLowerCase(), first = [], more = [];
        for (const c of Cities.CITIES) {
            const n = c.slice(0, c.indexOf("|")).toLowerCase();
            if (n.startsWith(q)) { first.push(c); if (first.length >= 6) break; }
            else if (more.length < 6 && (n.indexOf(q) >= 0 || c.split("|")[1].toLowerCase().startsWith(q))) more.push(c);
        }
        return first.concat(more).slice(0, 6);
    }
    onFoundChanged: lookZones = found.map(c => c.split("|")[4])
    Repeater {
        model: wc.found
        delegate: PlasmaComponents.ItemDelegate {
            required property string modelData
            readonly property var p: modelData.split("|")
            Layout.fillWidth: true
            contentItem: RowLayout {
                PlasmaComponents.Label { text: p[0]; Layout.fillWidth: true; elide: Text.ElideRight }
                PlasmaComponents.Label {
                    readonly property var off: wc.offsetOf(p[4])
                    text: p[1] + (off === null ? "" : "  ·  " + (wc.diffText(off) || i18n("same time")))
                    opacity: 0.6
                    font: Kirigami.Theme.smallFont
                }
            }
            onClicked: wc.addCity(modelData)
        }
    }

    PlasmaComponents.Label {
        visible: wc.entries.length === 0 && !wc.adding
        Layout.fillWidth: true
        text: i18n("No places yet – add one with +.")
        opacity: 0.6
        wrapMode: Text.WordWrap
    }

    // ---- the view ----------------------------------------------------------------------------
    Loader {
        visible: wc.items.length > 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: Kirigami.Units.gridUnit * 15
        sourceComponent: wc.view === 2 ? mapView : wc.view === 3 ? watchesView : orbitView
    }
    Component { id: orbitView; OrbitView { clock: wc } }
    Component { id: mapView; MapView { clock: wc } }
    Component { id: watchesView; WatchesView { clock: wc } }
}
