// V3: one analog watch – 12 hour marks, hour and minute hand, the digital time small above the
// centre, and a small 24-hour day dial at the bottom with that city's daylight and its own hand.
// Your place in the partner colour (with a halo in Glow). Repainted once a minute.
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: w
    property var item                  // one place (WorldClockBlock.items)
    property var pal
    property bool editing: false
    property real r: 50
    property real minuteMs: 0
    signal remove(int index)
    width: r * 2.3
    height: r * 2 + name.height + note.height + r * 0.15
    readonly property color tone: item && item.here ? pal.own : pal.accent

    Canvas {
        id: cv
        width: w.width
        height: w.r * 2 + w.r * 0.3
        renderStrategy: Canvas.Cooperative
        property var deps: [w.pal, w.item, w.r, w.minuteMs]
        onDepsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            if (!w.item) return;
            const P = w.pal, R = w.r, cx = width / 2, cy = R * 1.12, t = w.tone, rad = Math.PI / 180;
            if (P.glow) for (let k = 7; k > 0; k--) {
                c.beginPath(); c.arc(cx, cy, R + k * R * 0.035, 0, 2 * Math.PI);
                c.fillStyle = Qt.rgba(t.r, t.g, t.b, w.item.here ? 0.045 : 0.03); c.fill();
            }
            c.beginPath(); c.arc(cx, cy, R, 0, 2 * Math.PI); c.fillStyle = P.face; c.fill();
            c.lineWidth = Math.max(1.5, R * 0.035);
            c.strokeStyle = w.item.here ? t : Qt.rgba(P.accent.r, P.accent.g, P.accent.b, P.glow ? 0.9 : 0.6); c.stroke();
            // the day dial: that city's daylight on 24 hours, with its hand
            const sx = cx, sy = cy + R * 0.42, sr = R * 0.24, dl = w.item.daylight;
            c.beginPath(); c.arc(sx, sy, sr, 0, 2 * Math.PI); c.fillStyle = Qt.rgba(0, 0, 0, 0.25); c.fill();
            if (dl && dl.to > dl.from) {
                c.beginPath(); c.moveTo(sx, sy);
                c.arc(sx, sy, sr, ((dl.from / 60 - 12) / 24 * 360 - 90) * rad, ((dl.to / 60 - 12) / 24 * 360 - 90) * rad, false);
                c.closePath(); c.fillStyle = Qt.rgba(t.r, t.g, t.b, 0.45); c.fill();
            }
            const da = ((w.item.min / 60 - 12) / 24 * 360) * rad;
            c.beginPath(); c.moveTo(sx, sy); c.lineTo(sx + sr * Math.sin(da), sy - sr * Math.cos(da));
            c.lineWidth = Math.max(1, R * 0.02); c.strokeStyle = Qt.rgba(P.ink.r, P.ink.g, P.ink.b, 0.9); c.stroke();
            // 12 hour marks
            for (let i = 0; i < 12; i++) {
                const a = i * 30 * rad, big = i % 3 === 0, r0 = R * 0.95, L = big ? R * 0.13 : R * 0.08;
                c.beginPath(); c.moveTo(cx + r0 * Math.sin(a), cy - r0 * Math.cos(a)); c.lineTo(cx + (r0 - L) * Math.sin(a), cy - (r0 - L) * Math.cos(a));
                c.lineWidth = big ? R * 0.035 : R * 0.022; c.lineCap = "round";
                c.strokeStyle = Qt.rgba(P.ink.r, P.ink.g, P.ink.b, big ? 0.85 : 0.5); c.stroke();
            }
            // hands
            const h = Math.floor(w.item.min / 60), m = w.item.min % 60;
            const ah = ((h % 12) + m / 60) * 30 * rad, am = m * 6 * rad;
            c.beginPath(); c.moveTo(cx, cy); c.lineTo(cx + R * 0.5 * Math.sin(ah), cy - R * 0.5 * Math.cos(ah));
            c.lineWidth = R * 0.06; c.strokeStyle = w.item.here ? t : P.ink; c.stroke();
            c.beginPath(); c.moveTo(cx, cy); c.lineTo(cx + R * 0.8 * Math.sin(am), cy - R * 0.8 * Math.cos(am));
            c.lineWidth = R * 0.035; c.strokeStyle = t; c.stroke();
            c.beginPath(); c.arc(cx, cy, R * 0.05, 0, 2 * Math.PI); c.fillStyle = t; c.fill();
        }
    }
    PlasmaComponents.Label {
        anchors.horizontalCenter: parent.horizontalCenter
        y: w.r * 1.12 - w.r * 0.42
        text: w.item ? w.item.time : ""
        font.pixelSize: Math.max(8, w.r * 0.15)
        opacity: 0.75
    }
    PlasmaComponents.Label {
        id: name
        anchors.horizontalCenter: parent.horizontalCenter
        y: cv.height
        width: w.width
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: w.item ? w.item.name : ""
        color: w.item && w.item.here ? w.pal.own : w.pal.ink
        font.pixelSize: Math.max(10, w.r * 0.2)
        font.weight: w.item && w.item.here ? Font.Bold : Font.Normal
    }
    PlasmaComponents.Label {
        id: note
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: name.bottom
        text: w.item ? w.item.note : ""
        color: w.item && w.item.here ? w.pal.own : w.pal.dim
        font.pixelSize: Math.max(8, w.r * 0.15)
    }
    Rectangle {
        visible: w.editing
        width: Math.max(16, w.r * 0.32)
        height: width
        radius: width / 2
        x: w.width / 2 + w.r * 0.75 - width / 2
        y: w.r * 1.12 - w.r * 0.75 - height / 2
        color: Kirigami.Theme.negativeTextColor
        PlasmaComponents.Label { anchors.centerIn: parent; text: "×"; color: "white"; font.bold: true }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: w.remove(w.item.index) }
    }
}
