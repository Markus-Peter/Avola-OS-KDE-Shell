// V2 Map: the world in theme colours with the real night shadow (worked out from the sun's place
// this minute), a small sun where it stands overhead; the places in round bubbles above and below
// the map, each with a line to the city's real position. Land: Natural Earth 1:110m (public
// domain), code/world.js. Night: shaders/night.frag. Repainted once a minute.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import "../../code/world.js" as World
import "../../code/sun.js" as Sun

Item {
    id: v
    property var clock
    readonly property var pal: clock.pal
    readonly property real gap: Math.max(4, width * 0.012)
    readonly property real bubR: Math.max(18, Math.min(width / 13, height * 0.1))
    readonly property real mapH: Math.max(40, Math.min((width - 2 * gap) / 2, height - 2 * (2 * bubR + 2 * gap)))
    readonly property real mapW: mapH * 2
    readonly property real mapX: (width - mapW) / 2
    readonly property real mapY: (height - mapH) / 2
    function pos(lat, lon) { return { x: v.mapX + (lon + 180) / 360 * v.mapW, y: v.mapY + (90 - lat) / 180 * v.mapH }; }

    // bubbles: north of 15° above the map, the rest below; each row packed near its cities
    readonly property var placed: {
        const gs = clock.shownGroups.map((g, i) => {
            const ps = g.members.map(m => pos(m.lat, m.lon));
            return { i: i, ax: ps.reduce((s, p) => s + p.x, 0) / ps.length,
                     lat: g.members.reduce((s, m) => s + m.lat, 0) / g.members.length };
        });
        const D = 2 * v.bubR + v.gap, cap = Math.max(1, Math.floor((v.width + v.gap) / D));
        let top = gs.filter(g => g.lat >= 15), bottom = gs.filter(g => g.lat < 15);
        while (top.length > cap) { top.sort((a, b) => a.lat - b.lat); bottom.push(top.shift()); }
        while (bottom.length > cap) { bottom.sort((a, b) => b.lat - a.lat); top.push(bottom.shift()); }
        const pack = (row, y) => {
            row.sort((a, b) => a.ax - b.ax);
            let end = -v.gap;
            for (const g of row) { g.x = Math.max(v.bubR, g.ax, end + v.gap + v.bubR); end = g.x + v.bubR; }
            let start = v.width + v.gap;
            for (let k = row.length - 1; k >= 0; k--) {
                const g = row[k];
                g.x = Math.max(v.bubR, Math.min(g.x, start - v.gap - v.bubR, v.width - v.bubR));
                start = g.x - v.bubR;
            }
            for (const g of row) g.y = y;
        };
        pack(top, v.mapY - v.gap - v.bubR);
        pack(bottom, v.mapY + v.mapH + v.gap + v.bubR);
        const out = [];
        for (const g of top.concat(bottom)) out[g.i] = { x: g.x, y: g.y };
        return out;
    }

    // the map
    Item {
        id: map
        x: v.mapX; y: v.mapY; width: v.mapW; height: v.mapH
        clip: true
        Rectangle { anchors.fill: parent; color: v.pal.sea; radius: 6 }
        Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.15); radius: 6 }
        Shape {
            width: 360; height: 180
            transform: Scale { xScale: map.width / 360; yScale: map.height / 180 }
            ShapePath {
                fillColor: v.pal.land
                strokeColor: v.pal.coast
                strokeWidth: (v.pal.glow ? 1.0 : 0.9) * 360 / Math.max(1, map.width)
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: World.LAND }
            }
        }
        ShaderEffect {
            anchors.fill: parent
            readonly property var sun: Sun.subsolar(clock.minute)
            property color shade: "black"
            property real strength: v.pal.night
            property real subLat: sun.lat * Math.PI / 180
            property real subLon: sun.lon * Math.PI / 180
            fragmentShader: Qt.resolvedUrl("../../shaders/night.frag.qsb")
        }
    }
    Rectangle {
        x: map.x; y: map.y; width: map.width; height: map.height
        color: "transparent"; radius: 6
        border.width: 1
        border.color: Qt.rgba(v.pal.glow ? v.pal.accent.r : v.pal.ink.r, v.pal.glow ? v.pal.accent.g : v.pal.ink.g,
                              v.pal.glow ? v.pal.accent.b : v.pal.ink.b, 0.25)
    }
    // lines, dots, the sun
    Canvas {
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        property var deps: [v.pal, v.placed, v.width, v.height, clock.minuteMs]
        onDepsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const P = v.pal;
            const s = Sun.subsolar(clock.minute), sp = v.pos(s.lat, s.lon), sc = P.glow ? P.own : P.accent;
            c.strokeStyle = sc; c.lineWidth = 1.5;
            c.beginPath(); c.arc(sp.x, sp.y, 4.5, 0, 2 * Math.PI); c.stroke();
            for (let k = 0; k < 8; k++) {
                const a = k * Math.PI / 4;
                c.beginPath(); c.moveTo(sp.x + 7.5 * Math.cos(a), sp.y + 7.5 * Math.sin(a)); c.lineTo(sp.x + 11 * Math.cos(a), sp.y + 11 * Math.sin(a)); c.stroke();
            }
            clock.shownGroups.forEach((g, i) => {
                const b = v.placed[i];
                if (!b) return;
                for (const m of g.members) {
                    const d = v.pos(m.lat, m.lon), ang = Math.atan2(d.y - b.y, d.x - b.x);
                    c.beginPath(); c.moveTo(b.x + v.bubR * Math.cos(ang), b.y + v.bubR * Math.sin(ang)); c.lineTo(d.x, d.y);
                    c.lineWidth = 1.4; c.strokeStyle = g.here ? P.ownLine : P.line; c.stroke();
                    const col = g.here ? P.own : P.dot, rr = g.here ? 4.2 : 3.4;
                    if (P.glow) for (let k = 5; k > 0; k--) { c.beginPath(); c.arc(d.x, d.y, rr + k * 2, 0, 2 * Math.PI); c.fillStyle = Qt.rgba(col.r, col.g, col.b, 0.06); c.fill(); }
                    c.beginPath(); c.arc(d.x, d.y, rr, 0, 2 * Math.PI); c.fillStyle = col; c.fill();
                }
            });
        }
    }
    Repeater {
        model: clock.shownGroups
        Bubble {
            required property var modelData
            required property int index
            readonly property var p: v.placed[index] || { x: -999, y: -999 }
            x: p.x - width / 2
            y: p.y - height / 2
            r: v.bubR
            group: modelData
            pal: v.pal
            editing: clock.editing
            onRemove: (i) => clock.removeAt(i)
        }
    }
}
