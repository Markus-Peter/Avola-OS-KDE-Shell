// V1 Orbit: a 24-hour dial (noon on top, midnight at the bottom) with your daylight as a slice and
// the hand at your time; the places float around it in round bubbles, each with a line to its time.
// Bubbles that would touch are spread along the orbit; the line still ends at the exact minute.
// Drawn on one Canvas, repainted when the minute, the places or the colours change.
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: v
    property var clock
    readonly property var pal: clock.pal
    readonly property real side: Math.min(width, height)
    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property real dialR: v.side * 0.25
    readonly property real orbitR: v.side * 0.385
    readonly property real bubR: v.side * 0.098
    function angleOf(min) { return (min / 60 - 12) / 24 * 360; }        // degrees, 0 = top, clockwise
    function at(deg, rad) { const t = deg * Math.PI / 180; return { x: v.cx + rad * Math.sin(t), y: v.cy - rad * Math.cos(t) }; }

    // bubble angles: as close to their time as the neighbours allow
    readonly property var placed: {
        const g = clock.shownGroups.map((x, i) => ({ i: i, want: angleOf(x.min), a: angleOf(x.min) }));
        const n = g.length;
        if (!n) return [];
        const gap = Math.min(360 / n, 2 * Math.asin(Math.min(1, (bubR + v.side * 0.012) / orbitR)) * 180 / Math.PI);
        g.sort((p, q) => p.want - q.want);
        for (let it = 0; it < 300; it++) {
            for (let k = 0; k < n; k++) {
                const p = g[k], q = g[(k + 1) % n];
                let d = q.a - p.a; if (k === n - 1) d += 360;
                if (n > 1 && d < gap) { const push = (gap - d) / 2; p.a -= push; q.a += push; }
            }
            for (const p of g) p.a += (p.want - p.a) * 0.02;
        }
        const out = [];
        for (const p of g) out[p.i] = p.a;
        return out;
    }

    Canvas {
        id: cv
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        property var deps: [v.pal, v.placed, v.width, v.height, clock.minuteMs, clock.hereDaylight]
        onDepsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const P = v.pal, R = v.dialR, rad = Math.PI / 180;
            const arc = (from, to) => { c.beginPath(); c.moveTo(v.cx, v.cy);
                c.arc(v.cx, v.cy, R, (v.angleOf(from) - 90) * rad, (v.angleOf(to) - 90) * rad, false); c.closePath(); };
            const dl = clock.hereDaylight;
            if (dl && P.glow) { arc(dl.to, dl.from + 1440); c.fillStyle = P.nightArc; c.fill(); }
            if (dl && dl.to > dl.from) { arc(dl.from, dl.to); c.fillStyle = P.wedge; c.fill(); }
            if (P.glow) for (let k = 6; k > 0; k--) {
                c.beginPath(); c.arc(v.cx, v.cy, R, 0, 2 * Math.PI);
                c.lineWidth = 2 + k * 3; c.strokeStyle = Qt.rgba(P.accent.r, P.accent.g, P.accent.b, 0.035); c.stroke();
            }
            c.beginPath(); c.arc(v.cx, v.cy, R, 0, 2 * Math.PI); c.lineWidth = Math.max(1.5, R * 0.02); c.strokeStyle = P.ring; c.stroke();
            for (let h = 0; h < 24; h++) {
                const big = h % 6 === 0, a = v.at(h * 15 + 180, R), b = v.at(h * 15 + 180, R - (big ? R * 0.1 : R * 0.045));
                c.beginPath(); c.moveTo(a.x, a.y); c.lineTo(b.x, b.y);
                c.lineWidth = big ? 2 : 1.2; c.strokeStyle = Qt.rgba(P.ink.r, P.ink.g, P.ink.b, big ? 0.55 : 0.25); c.stroke();
            }
            // lines from the bubbles to their time, and a dot on the dial
            clock.shownGroups.forEach((g, i) => {
                const pa = v.placed[i];
                if (pa === undefined) return;
                const b = v.at(pa, v.orbitR), d = v.at(v.angleOf(g.min), R);
                const ang = Math.atan2(d.y - b.y, d.x - b.x);
                c.beginPath(); c.moveTo(b.x + v.bubR * Math.cos(ang), b.y + v.bubR * Math.sin(ang)); c.lineTo(d.x, d.y);
                c.lineWidth = 1.5; c.strokeStyle = g.here ? P.ownLine : P.line; c.stroke();
                const col = g.here ? P.own : P.dot, rr = g.here ? 4.5 : 3.6;
                if (P.glow) for (let k = 5; k > 0; k--) { c.beginPath(); c.arc(d.x, d.y, rr + k * 2, 0, 2 * Math.PI); c.fillStyle = Qt.rgba(col.r, col.g, col.b, 0.05); c.fill(); }
                c.beginPath(); c.arc(d.x, d.y, rr, 0, 2 * Math.PI); c.fillStyle = col; c.fill();
            });
            // the hand: your time
            const now = ((clock.minute.getUTCHours() * 60 + clock.minute.getUTCMinutes() + clock.hereOffset) % 1440 + 1440) % 1440;
            const tip = v.at(v.angleOf(now), R * 0.78);
            c.beginPath(); c.moveTo(v.cx, v.cy); c.lineTo(tip.x, tip.y); c.lineCap = "round";
            c.lineWidth = Math.max(2.5, R * 0.03); c.strokeStyle = P.own; c.stroke();
            c.beginPath(); c.arc(v.cx, v.cy, Math.max(3.5, R * 0.045), 0, 2 * Math.PI); c.fillStyle = P.own; c.fill();
        }
    }
    // 12 / 18 / 0 / 6 and your time in the middle
    Repeater {
        model: [12, 18, 0, 6]
        PlasmaComponents.Label {
            required property int modelData
            readonly property var p: v.at(v.angleOf(modelData * 60), v.dialR * 0.78)
            x: p.x - width / 2
            y: p.y - height / 2
            text: modelData
            font: Kirigami.Theme.smallFont
            color: v.pal.ink
            opacity: 0.6
        }
    }
    PlasmaComponents.Label {
        anchors.horizontalCenter: parent.horizontalCenter
        y: v.cy - v.dialR * 0.42 - height / 2
        text: clock.hhmm(((clock.minute.getUTCHours() * 60 + clock.minute.getUTCMinutes() + clock.hereOffset) % 1440 + 1440) % 1440)
        font.pixelSize: Math.max(14, v.dialR * 0.26)
        font.weight: Font.Bold
        color: v.pal.ink
    }
    Repeater {
        model: clock.shownGroups
        Bubble {
            required property var modelData
            required property int index
            readonly property var p: v.placed[index] === undefined ? { x: -999, y: -999 } : v.at(v.placed[index], v.orbitR)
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
