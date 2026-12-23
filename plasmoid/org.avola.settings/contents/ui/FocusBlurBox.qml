// Focus blur – Avola settings → Desktop → Background (Markus 2026-12-20), like Lightroom's radial and
// graduated filters, on every background and with every theme:
//   Off | Radial | Linear. Off = the rows below collapse.
//   Radial: a sharp circle (centre, sharp radius), a soft edge, blur strength.
//   Linear: a horizontal line (position, which side is blurred), a soft edge, blur strength.
//   Rows that don't belong to the chosen filter are greyed out. "Place on desktop…" opens FocusPlacer.
//   Lock screen: sharp (default) or blurred too.
// Everything runs `avola-wallpaper blur …` (Avola Desktop draws it; KDE's own wallpaper plugins have no
// filter – while it is off they show the background as always).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: fb
    property var panel
    property var b: ({ kind: "off", x: 0.5, y: 0.5, r: 0.24, edge: 0.16, line: 0.45, side: "top", strength: 50, lock: "sharp" })
    readonly property bool on: b.kind !== "off"
    readonly property bool radial: b.kind === "radial"
    readonly property bool linear: b.kind === "linear"
    Layout.fillWidth: true
    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    function refresh() {
        panel.app.exec.run("avola-wallpaper blur status", (code, out) => {
            try { fb.b = JSON.parse(out); } catch (e) {}
        });
    }
    function set(args) { panel.act("avola-wallpaper blur " + args); }

    Field { label: i18n("Focus blur")
        Seg {
            Layout.fillWidth: true
            options: [["off", i18n("Off")], ["radial", i18n("Radial")], ["linear", i18n("Linear")]]
            value: fb.b.kind
            onPicked: (v) => fb.set(v)
        }
    }
    // everything else only while a filter is on (Markus 2026-12-20: off = collapsed)
    ColumnLayout {
        visible: fb.on
        Layout.fillWidth: true
        spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

        Field { label: fb.radial ? i18n("Spot") : i18n("Line")
            PillButton {
                Layout.fillWidth: true
                text: i18n("Place on desktop…")
                icon.name: fb.radial ? "draw-circle" : "draw-line"
                onClicked: placer.open()
            }
            PillButton {
                icon.name: "edit-undo"
                PlasmaComponents.ToolTip.text: fb.radial ? i18n("Back to the middle") : i18n("Back to the default line")
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: fb.set(fb.radial ? "set x=0.5 y=0.5" : "set line=0.45")
            }
        }
        Field { label: i18n("Sharp radius")
            enabled: fb.radial
            opacity: enabled ? 1 : 0.4
            Sleek {
                id: rS
                Layout.fillWidth: true
                from: 3; to: 60; step: 1
                value: Math.round(fb.b.r * 100)
                onPressedChanged: if (!pressed) fb.set("set r=" + (v / 100))
            }
            PlasmaComponents.Label { text: rS.v + " %"; font: Kirigami.Theme.smallFont }
        }
        Field { label: i18n("Line position")
            enabled: fb.linear
            opacity: enabled ? 1 : 0.4
            Sleek {
                id: lS
                Layout.fillWidth: true
                from: 5; to: 95; step: 1
                value: Math.round(fb.b.line * 100)
                onPressedChanged: if (!pressed) fb.set("set line=" + (v / 100))
            }
            PlasmaComponents.Label { text: lS.v + " %"; font: Kirigami.Theme.smallFont }
        }
        Field { label: i18n("Blurred side")
            enabled: fb.linear
            opacity: enabled ? 1 : 0.4
            Seg {
                Layout.fillWidth: true
                options: [["top", i18n("Above the line")], ["bottom", i18n("Below the line")]]
                value: fb.b.side
                onPicked: (v) => fb.set("set side=" + v)
            }
        }
        Field { label: i18n("Soft edge")
            Sleek {
                id: eS
                Layout.fillWidth: true
                from: 0; to: 60; step: 1
                value: Math.round(fb.b.edge * 100)
                onPressedChanged: if (!pressed) fb.set("set edge=" + (v / 100))
            }
            PlasmaComponents.Label { text: eS.v + " %"; font: Kirigami.Theme.smallFont }
        }
        Field { label: i18n("Blur strength")
            Sleek {
                id: sS
                Layout.fillWidth: true
                from: 0; to: 100; step: 5
                value: fb.b.strength
                onPressedChanged: if (!pressed) fb.set("set strength=" + v)
            }
            PlasmaComponents.Label { text: sS.v + " %"; font: Kirigami.Theme.smallFont }
        }
        Field { label: i18n("Lock screen")
            Seg {
                Layout.fillWidth: true
                options: [["sharp", i18n("Sharp")], ["blur", i18n("Blurred too")]]
                value: fb.b.lock
                onPicked: (v) => fb.set("lock " + v)
            }
        }
    }

    Loader {
        id: placer
        function open() { if (item) item.start(); else source = "FocusPlacer.qml"; }
        onLoaded: { item.panel = fb.panel; item.box = fb; item.start(); }
    }
}
