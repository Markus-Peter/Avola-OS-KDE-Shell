// World clock: up to 4 places on one 24-hour day band (Markus 2026-12-21, design C1).
// Each place is a mark at its own time of day; places with the same time share one mark
// ("Vienna · Madrid"); your own time zone is drawn in the accent, the others in the text colour
// with their difference to you. Labels sit above the band, and move below it (with a thin line
// to their mark) when they would overlap. The light part of the band is daylight where you are
// (sunrise / sunset worked out from your time zone's place in /usr/share/zoneinfo/zone1970.tab).
// Times come from Plasma's time service – the same one KDE's Digital Clock uses; redrawn once a
// minute, nothing moves in between.
// Places are kept in the widget's own setting (worldClocks) AND in
// ~/.local/state/avola/world-clocks.json, so they come back if the bar was rebuilt or the widget
// added again (VM 2026-12-21: a place was gone after the update); avola-layout carries the
// widget's settings over too.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: wc
    property var app
    property var card
    spacing: Kirigami.Units.smallSpacing

    readonly property var zones: Plasmoid.configuration.worldClocks || []
    property bool adding: false
    property bool editing: false

    // ---- time ------------------------------------------------------------------------------
    P5Support.DataSource {
        id: time
        engine: "time"
        connectedSources: wc.zones.concat(["Local"])
        interval: 60000
        intervalAlignment: P5Support.Types.AlignToMinute
    }
    readonly property string localZone: (time.data["Local"] || {})["Timezone"] || ""
    readonly property int hereOffset: wc.app ? -wc.app.now.getTimezoneOffset() : 0     // minutes

    function city(z) { return z.split("/").pop().replace(/_/g, " "); }
    function offsetOf(z) {                                   // minutes east of UTC, or null
        const d = time.data[z];
        return d && d["Offset"] !== undefined ? Math.round(d["Offset"] / 60) : null;
    }
    function minutesOf(z) {                                  // the place's time of day, 0…1439
        const off = offsetOf(z);
        if (off === null || !wc.app) return -1;
        const n = wc.app.now;
        return (((n.getUTCHours() * 60 + n.getUTCMinutes() + off) % 1440) + 1440) % 1440;
    }
    function hhmm(m) { const h = Math.floor(m / 60), mm = m % 60; return (h < 10 ? "0" : "") + h + ":" + (mm < 10 ? "0" : "") + mm; }
    function diffText(off) {
        const d = (off - wc.hereOffset) / 60;
        if (d === 0) return "";
        const a = Math.abs(d), s = Number.isInteger(a) ? String(a) : a.toFixed(1);
        return (d > 0 ? "+" : "−") + s + " h";
    }

    // places grouped by time: [{x (0…1), time, names, here, diff}]
    readonly property var groups: {
        const by = {};
        const order = [];
        for (const z of wc.zones) {
            const m = minutesOf(z);
            if (m < 0) continue;
            const key = String(m);
            if (!by[key]) { by[key] = { m: m, names: [], here: false, off: offsetOf(z) }; order.push(key); }
            by[key].names.push(city(z));
            if (z === wc.localZone || offsetOf(z) === wc.hereOffset) by[key].here = true;
        }
        return order.map(k => by[k]).sort((a, b) => a.m - b.m).map(g => ({
            x: g.m / 1440, time: hhmm(g.m), names: g.names.join(" · "), here: g.here,
            diff: g.here ? "" : diffText(g.off)
        }));
    }

    // ---- daylight where you are (zone1970.tab gives the zone's place) ----------------------
    property var place: null                                 // {lat, lon}
    onLocalZoneChanged: loadPlace()
    onAppChanged: { loadPlace(); restoreZones(); }
    function loadPlace() { if (wc.localZone && wc.app) wc.app.exec.run(
        "awk -F'\\t' -v z=" + wc.app.q(wc.localZone) + " '$3==z{print $2; exit}' /usr/share/zoneinfo/zone1970.tab",
        (code, out) => {
            const m = /^([+-])(\d{2})(\d{2})(\d{2})?([+-])(\d{3})(\d{2})(\d{2})?/.exec(out.trim());
            if (!m) return;
            const lat = (m[1] === "-" ? -1 : 1) * (+m[2] + m[3] / 60 + (m[4] ? m[4] / 3600 : 0));
            const lon = (m[5] === "-" ? -1 : 1) * (+m[6] + m[7] / 60 + (m[8] ? m[8] / 3600 : 0));
            wc.place = { lat: lat, lon: lon };
        }); }
    // NOAA's simple sun formula: sunrise / sunset in local minutes, or all day / no day
    readonly property var daylight: {
        if (!wc.place || !wc.app) return null;
        const n = wc.app.now, rad = Math.PI / 180;
        const doy = Math.floor((Date.UTC(n.getFullYear(), n.getMonth(), n.getDate()) - Date.UTC(n.getFullYear(), 0, 0)) / 86400000);
        const g = 2 * Math.PI / 365 * (doy - 1);
        const eqt = 229.18 * (0.000075 + 0.001868 * Math.cos(g) - 0.032077 * Math.sin(g)
                    - 0.014615 * Math.cos(2 * g) - 0.040849 * Math.sin(2 * g));
        const decl = 0.006918 - 0.399912 * Math.cos(g) + 0.070257 * Math.sin(g) - 0.006758 * Math.cos(2 * g)
                    + 0.000907 * Math.sin(2 * g) - 0.002697 * Math.cos(3 * g) + 0.00148 * Math.sin(3 * g);
        const lat = wc.place.lat * rad;
        const cosH = Math.cos(90.833 * rad) / (Math.cos(lat) * Math.cos(decl)) - Math.tan(lat) * Math.tan(decl);
        if (cosH > 1) return { from: 0, to: 0 };             // polar night
        if (cosH < -1) return { from: 0, to: 1440 };         // midnight sun
        const ha = Math.acos(cosH) / rad;
        return { from: 720 - 4 * (wc.place.lon + ha) - eqt + wc.hereOffset,
                 to: 720 - 4 * (wc.place.lon - ha) - eqt + wc.hereOffset };
    }

    // ---- places: kept in the widget AND in a small file (survives a rebuilt bar) -----------
    readonly property string keepFile: "${XDG_STATE_HOME:-$HOME/.local/state}/avola/world-clocks.json"
    function setZones(list) {
        Plasmoid.configuration.worldClocks = list;
        if (wc.app) wc.app.exec.run("mkdir -p \"$(dirname " + keepFile + ")\" && printf '%s\\n' "
                                    + wc.app.q(JSON.stringify(list)) + " > " + keepFile);
    }
    Component.onCompleted: restoreZones()
    function restoreZones() { if (wc.zones.length === 0 && wc.app) wc.app.exec.run("cat " + keepFile + " 2>/dev/null", (code, out) => {
        try {
            const list = JSON.parse(out);
            if (Array.isArray(list) && list.length && wc.zones.length === 0)
                Plasmoid.configuration.worldClocks = list.filter(z => typeof z === "string").slice(0, 4);
        } catch (e) {}
    }); }

    // ---- the band ----------------------------------------------------------------------------
    readonly property real k: 1.2                            // Markus: marks and text 20 % bigger
    readonly property real bandH: Math.round(Kirigami.Units.gridUnit * 0.75 * k)
    readonly property real markH: Math.round(bandH * 1.9)
    readonly property color accent: Kirigami.Theme.highlightColor
    readonly property color ink: Kirigami.Theme.textColor

    Item {
        id: band
        visible: wc.groups.length > 0
        Layout.fillWidth: true
        // hour scale + row of labels above + band + row below
        readonly property real scaleH: hourMetrics.height
        readonly property real rowH: labelMetrics.height * 1.15
        readonly property real bandY: scaleH + rowH + Kirigami.Units.smallSpacing
        Layout.preferredHeight: bandY + wc.bandH + rowH * 1.6

        TextMetrics { id: hourMetrics; font: Kirigami.Theme.smallFont; text: "24:00" }
        TextMetrics { id: labelMetrics; font.pointSize: Kirigami.Theme.defaultFont.pointSize * wc.k * 0.95; text: "Mg" }

        // hour scale
        Repeater {
            model: [0, 6, 12, 18, 24]
            PlasmaComponents.Label {
                required property int modelData
                y: 0
                x: Math.max(0, Math.min(band.width - width, band.width * modelData / 24 - width / 2))
                text: modelData + ":00"
                font: Kirigami.Theme.smallFont
                opacity: 0.6
            }
        }
        // the band, with daylight where you are
        Rectangle {
            id: track
            y: band.bandY
            width: band.width
            height: wc.bandH
            radius: height / 2
            color: Qt.rgba(0, 0, 0, 0.28)
            clip: true
            Rectangle {
                visible: !!wc.daylight
                readonly property real from: wc.daylight ? Math.max(0, wc.daylight.from) / 1440 : 0
                readonly property real to: wc.daylight ? Math.min(1440, wc.daylight.to) / 1440 : 0
                x: track.width * from
                width: Math.max(0, track.width * (to - from))
                height: track.height
                color: Qt.rgba(wc.accent.r, wc.accent.g, wc.accent.b, 0.28)
            }
        }

        // label layout: above the band first; below (with a line) when it would overlap
        property var placed: []
        // pack one row: labels in mark order, each as close to its mark as the others allow
        function pack(items) {
            const pad = Kirigami.Units.smallSpacing * 2, W = band.width;
            items.sort((a, b) => a.mx - b.mx);
            let end = -pad;
            for (const it of items) { it.x = Math.max(0, it.mx - it.w / 2, end + pad); end = it.x + it.w; }
            let start = W + pad;
            for (let j = items.length - 1; j >= 0; j--) {
                const it = items[j];
                it.x = Math.max(0, Math.min(it.x, start - pad - it.w, W - it.w));
                start = it.x;
            }
            return items;
        }
        function relayout() {
            const W = band.width;
            const all = wc.groups.map((g, i) => ({ i: i, mx: W * g.x, here: g.here,
                                                   w: labels.itemAt(i) ? labels.itemAt(i).implicitWidth : 0 }));
            // above the band: your own place, then every other that still fits near its mark;
            // the rest below the band, with a thin line to its mark
            const top = all.filter(it => it.here), bottom = [];
            for (const it of all.filter(it => !it.here).sort((a, b) => a.mx - b.mx)) {
                const tryTop = pack(top.concat([Object.assign({}, it)]).map(o => Object.assign({}, o)));
                const ok = tryTop.every(o => Math.abs(o.x + o.w / 2 - o.mx) <= o.w / 2);
                (ok ? top : bottom).push(it);
            }
            const out = [];
            for (const o of pack(top.map(o => Object.assign({}, o)))) out[o.i] = { row: 0, x: o.x, w: o.w, mx: o.mx };
            for (const o of pack(bottom.map(o => Object.assign({}, o)))) out[o.i] = { row: 1, x: o.x, w: o.w, mx: o.mx };
            band.placed = out;
        }
        onWidthChanged: Qt.callLater(relayout)
        Connections { target: wc; function onGroupsChanged() { Qt.callLater(band.relayout); } }

        // marks
        Repeater {
            model: wc.groups
            Rectangle {
                required property var modelData
                required property int index
                readonly property var p: band.placed[index]
                readonly property bool below: !!p && p.row === 1
                width: Math.max(2, Math.round((modelData.here ? 3 : 2) * wc.k))
                radius: width / 2
                x: band.width * modelData.x - width / 2
                y: band.bandY + wc.bandH / 2 - wc.markH / 2
                height: wc.markH
                color: modelData.here ? wc.accent : wc.ink
            }
        }
        // thin lines from a mark to a label that had to move or go below
        Repeater {
            model: wc.groups
            Shape {
                id: line
                required property var modelData
                required property int index
                readonly property var p: band.placed[index]
                visible: !!p && (p.row === 1 || Math.abs(p.x + p.w / 2 - p.mx) > p.w / 2)
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                readonly property real ey: !p ? 0 : p.row === 1 ? band.bandY + wc.bandH / 2 + wc.markH / 2
                                                             : band.bandY + wc.bandH / 2 - wc.markH / 2
                readonly property real ly: !p ? 0 : p.row === 1 ? band.bandY + wc.bandH + band.rowH * 0.55
                                                             : band.scaleH + band.rowH * 0.95
                readonly property real lx: !p ? 0 : Math.max(p.x + 4, Math.min(p.x + p.w - 4, p.mx))
                ShapePath {
                    strokeColor: Qt.rgba(wc.ink.r, wc.ink.g, wc.ink.b, 0.45)
                    strokeWidth: 1
                    fillColor: "transparent"
                    startX: line.p ? line.p.mx : 0; startY: line.ey
                    PathLine { x: line.p ? line.p.mx : 0; y: (line.ey + line.ly) / 2 }
                    PathLine { x: line.lx; y: line.ly }
                }
            }
        }
        // labels
        Repeater {
            id: labels
            model: wc.groups
            PlasmaComponents.Label {
                required property var modelData
                required property int index
                readonly property var p: band.placed[index]
                x: p ? p.x : -10000
                y: !p ? 0 : p.row === 0 ? band.scaleH : band.bandY + wc.bandH + band.rowH * 0.55
                onImplicitWidthChanged: Qt.callLater(band.relayout)
                textFormat: Text.StyledText
                // names and time; the difference to you smaller and dimmer
                readonly property color dim: Qt.rgba(wc.ink.r, wc.ink.g, wc.ink.b, 0.6)
                text: (modelData.here ? "<b>" : "") + modelData.names + "&nbsp;&nbsp;" + modelData.time
                      + (modelData.here ? "</b>" : "")
                      + (modelData.diff ? "&nbsp;&nbsp;<font size=\"-1\" color=\"" + dim + "\">" + modelData.diff + "</font>" : "")
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * wc.k * 0.95
                color: modelData.here ? wc.accent : wc.ink
            }
        }
    }

    PlasmaComponents.Label {
        visible: wc.zones.length === 0 && !wc.adding
        text: "No places yet."
        opacity: 0.6
    }

    // ---- edit: remove places ----------------------------------------------------------------
    Flow {
        visible: wc.editing && wc.zones.length > 0
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        Repeater {
            model: wc.zones
            PlasmaComponents.ToolButton {
                required property string modelData
                icon.name: "edit-delete-remove"
                text: wc.city(modelData)
                onClicked: wc.setZones(wc.zones.filter(z => z !== modelData))
            }
        }
    }

    RowLayout {
        visible: !wc.adding
        PlasmaComponents.ToolButton {
            visible: wc.zones.length < 4
            icon.name: "list-add"
            text: "Add a place"
            onClicked: { wc.adding = true; wc.editing = false; search.text = ""; search.forceActiveFocus(); }
        }
        PlasmaComponents.ToolButton {
            visible: wc.zones.length > 0
            icon.name: wc.editing ? "dialog-ok-apply" : "document-edit"
            text: wc.editing ? "Done" : "Remove …"
            onClicked: wc.editing = !wc.editing
        }
    }

    // Adding: type a city, pick it from the time zones Plasma knows
    PlasmaComponents.TextField {
        id: search
        visible: wc.adding
        Layout.fillWidth: true
        placeholderText: "City, e.g. Tokyo"
        onActiveFocusChanged: if (wc.app) wc.app.keepOpen = activeFocus
        Keys.onEscapePressed: wc.adding = false
        onAccepted: if (matches.count > 0) wc.pick(matches.model[0])
    }
    readonly property var allZones: time.sources.filter(z => z.indexOf("/") > 0)
    ListView {
        id: matches
        visible: wc.adding && search.text.length >= 2
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(count, 4) * Kirigami.Units.gridUnit * 1.6
        clip: true
        model: search.text.length < 2 ? [] : wc.allZones.filter(z =>
            z.toLowerCase().replace(/_/g, " ").indexOf(search.text.toLowerCase()) >= 0).slice(0, 20)
        delegate: PlasmaComponents.ItemDelegate {
            required property string modelData
            width: ListView.view.width
            text: wc.city(modelData) + "  ·  " + modelData
            onClicked: wc.pick(modelData)
        }
    }
    Item { Layout.fillHeight: true }        // keeps the rows at the top

    function pick(z) {
        if (wc.zones.indexOf(z) < 0) wc.setZones(wc.zones.concat([z]).slice(0, 4));
        wc.adding = false;
        if (wc.app) wc.app.keepOpen = false;
    }
}
