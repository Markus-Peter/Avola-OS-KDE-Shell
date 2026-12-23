// "Place on desktop…" for the focus blur: a see-through layer over the whole screen (KDE's own
// "show desktop" is switched on while it is open, so the background can be seen). Radial: drag the
// middle to move the sharp circle, the solid ring for the sharp radius, the dashed ring for the soft
// edge. Linear: drag the line, the dashed line for the soft edge, the arrow button flips the blurred
// side. Scroll = blur strength. The background follows while dragging (avola-wallpaper blur set, at
// most every 0.3 s). Esc / Cancel = back to what it was; Enter / ✓ Done = keep.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Window {
    id: pl
    property var panel
    property var box
    property var b: ({})          // the values being placed
    property var before: ({})     // for Cancel
    readonly property bool radial: b.kind !== "linear"
    readonly property real shortSide: Math.min(width, height)
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
    color: "transparent"
    title: i18n("Focus blur")

    function start() {
        pl.b = Object.assign({}, box.b);
        pl.before = Object.assign({}, box.b);
        busctl(true);
        pl.showFullScreen();
        pl.requestActivate();
        surface.forceActiveFocus();
    }
    function busctl(on) {
        panel.app.exec.run("busctl --user call org.kde.KWin /KWin org.kde.KWin showDesktop b " + (on ? "true" : "false"), () => {});
    }
    function args(v) {
        return "set x=" + v.x.toFixed(4) + " y=" + v.y.toFixed(4) + " r=" + v.r.toFixed(4) + " edge=" + v.edge.toFixed(4)
             + " line=" + v.line.toFixed(4) + " side=" + v.side + " strength=" + Math.round(v.strength);
    }
    property bool dirty: false
    function changed() { dirty = true; if (!throttle.running) throttle.start(); }
    Timer {
        id: throttle
        interval: 300
        onTriggered: if (pl.dirty) { pl.dirty = false; panel.app.exec.run("avola-wallpaper blur " + pl.args(pl.b), () => {}); }
    }
    function finish(keep) {
        throttle.stop();
        panel.act("avola-wallpaper blur " + pl.args(keep ? pl.b : pl.before));
        busctl(false);
        pl.close();
    }
    function upd(k, v) { const n = Object.assign({}, pl.b); n[k] = v; pl.b = n; changed(); }
    function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

    readonly property color acc: Kirigami.Theme.highlightColor
    readonly property real cx: b.x * width
    readonly property real cy: b.y * height
    readonly property real rPx: b.r * shortSide
    readonly property real fPx: b.edge * shortSide
    readonly property real lineY: b.line * height

    Item {
        id: surface
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: pl.finish(false)
        Keys.onReturnPressed: pl.finish(true)
        Keys.onEnterPressed: pl.finish(true)

        Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.12) }
        WheelHandler {
            onWheel: (e) => pl.upd("strength", pl.clamp(pl.b.strength + (e.angleDelta.y > 0 ? 5 : -5), 0, 100))
        }

        // ---- radial ----
        Rectangle {                              // soft edge (dashed look: a thin ring)
            visible: pl.radial
            x: pl.cx - width / 2; y: pl.cy - height / 2
            width: 2 * (pl.rPx + pl.fPx); height: width; radius: width / 2
            color: "transparent"; border.width: 2; border.color: Qt.rgba(pl.acc.r, pl.acc.g, pl.acc.b, 0.6)
        }
        Rectangle {                              // sharp radius
            visible: pl.radial
            x: pl.cx - width / 2; y: pl.cy - height / 2
            width: 2 * pl.rPx; height: width; radius: width / 2
            color: "transparent"; border.width: 2; border.color: pl.acc
        }
        Handle {                                 // the middle: move
            visible: pl.radial; big: true
            x: pl.cx - width / 2; y: pl.cy - height / 2
            onMoved: (px, py) => { pl.upd("x", pl.clamp(px / pl.width, 0, 1)); pl.upd("y", pl.clamp(py / pl.height, 0, 1)); }
        }
        Handle {                                 // on the sharp ring
            visible: pl.radial
            x: pl.cx + pl.rPx * Math.cos(-0.6) - width / 2; y: pl.cy + pl.rPx * Math.sin(-0.6) - height / 2
            onMoved: (px, py) => pl.upd("r", pl.clamp(Math.hypot(px - pl.cx, py - pl.cy) / pl.shortSide, 0.03, 0.6))
        }
        Handle {                                 // on the soft-edge ring
            visible: pl.radial; hollow: true
            x: pl.cx + (pl.rPx + pl.fPx) * Math.cos(0.5) - width / 2; y: pl.cy + (pl.rPx + pl.fPx) * Math.sin(0.5) - height / 2
            onMoved: (px, py) => pl.upd("edge", pl.clamp(Math.hypot(px - pl.cx, py - pl.cy) / pl.shortSide - pl.b.r, 0, 0.6))
        }

        // ---- linear ----
        Rectangle {                              // the line
            visible: !pl.radial
            width: parent.width; height: 2; y: pl.lineY - 1
            color: pl.acc
        }
        Rectangle {                              // where the soft edge ends
            visible: !pl.radial
            width: parent.width; height: 2
            y: pl.lineY + (pl.b.side === "bottom" ? 1 : -1) * pl.fPx - 1
            color: Qt.rgba(pl.acc.r, pl.acc.g, pl.acc.b, 0.55)
        }
        Handle {
            visible: !pl.radial; big: true
            x: pl.width * 0.5 - width / 2; y: pl.lineY - height / 2
            onMoved: (px, py) => pl.upd("line", pl.clamp(py / pl.height, 0.02, 0.98))
        }
        Handle {
            visible: !pl.radial; hollow: true
            x: pl.width * 0.62 - width / 2
            y: pl.lineY + (pl.b.side === "bottom" ? 1 : -1) * pl.fPx - height / 2
            onMoved: (px, py) => pl.upd("edge", pl.clamp(Math.abs(py - pl.lineY) / pl.shortSide, 0, 0.6))
        }
        PillButton {                             // flip the blurred side
            visible: !pl.radial
            x: pl.width * 0.38 - width / 2; y: pl.lineY - height / 2
            icon.name: pl.b.side === "bottom" ? "go-down" : "go-up"
            text: pl.b.side === "bottom" ? i18n("Blur below") : i18n("Blur above")
            onClicked: pl.upd("side", pl.b.side === "bottom" ? "top" : "bottom")
        }

        // toolbar
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.08
            width: row.implicitWidth + Kirigami.Units.largeSpacing * 2
            height: row.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: height / 2
            color: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b, 0.92)
            RowLayout {
                id: row
                anchors.centerIn: parent
                PlasmaComponents.Label {
                    text: i18n("%1 · scroll = blur %2 %", pl.radial ? i18n("Drag the middle to move it · the rings to size them")
                                                                  : i18n("Drag the line · the faint line for the soft edge"),
                               Math.round(pl.b.strength || 0))
                    opacity: 0.75
                    font: Kirigami.Theme.smallFont
                }
                PillButton { text: i18n("Cancel"); onClicked: pl.finish(false) }
                PillButton { text: i18n("✓ Done"); accent: true; onClicked: pl.finish(true) }
            }
        }
    }

    component Handle: Rectangle {
        id: h
        property bool big: false
        property bool hollow: false
        signal moved(real px, real py)
        width: big ? 24 : 16; height: width; radius: width / 2
        color: hollow || big ? Kirigami.Theme.backgroundColor : pl.acc
        border.width: 2; border.color: pl.acc
        Rectangle { visible: h.big; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: pl.acc }
        DragHandler {
            target: null
            cursorShape: h.big ? Qt.SizeAllCursor : Qt.SizeFDiagCursor
            onCentroidChanged: if (active) {
                const p = h.mapToItem(surface, centroid.position.x, centroid.position.y);
                h.moved(p.x, p.y);
            }
        }
    }
}
