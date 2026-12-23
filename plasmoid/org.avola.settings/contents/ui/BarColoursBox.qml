// Colours in the bar – Avola settings → Desktop (Markus 2026-12-20):
//   Bar icons:  Text colour | Accent | Partner
//   Dock halo:  Accent | Partner
// Each "Partner" gets its own ◀ ● ▶ stepper through the colours that go with the accent: the theme's
// own partner first (if it has one), then the opposite, two near opposites, two neighbours and a
// soft one. Worked out from KDE's accent, so they follow every theme and accent; the choice is kept
// as a position. Everything runs `avola-partner …`.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: bc
    property var panel
    property var j: ({ icons: "text", halo: "accent", partners: [], haloSupported: true })
    Layout.fillWidth: true
    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    function refresh() {
        panel.app.exec.run("avola-partner json", (code, out) => {
            try { bc.j = JSON.parse(out); } catch (e) {}
        });
    }

    // ◀ ● name n/N ▶ for icons or halo
    component Stepper: RowLayout {
        id: st
        property string which
        readonly property var list: bc.j.partners || []
        readonly property int idx: Math.max(0, list.findIndex(p => p.key === bc.j[which + "Partner"]))
        readonly property var cur: list.length ? list[idx] : ({ name: "", colour: "transparent" })
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing
        PlasmaComponents.ToolButton {
            text: "◀"
            enabled: !bc.panel.busy && st.list.length > 1
            onClicked: bc.panel.act("avola-partner step " + st.which + " prev")
            PlasmaComponents.ToolTip { text: i18n("Previous partner colour") }
        }
        Rectangle {
            implicitWidth: Kirigami.Units.gridUnit * 0.9
            implicitHeight: implicitWidth
            radius: width / 2
            color: st.cur.colour
            border.width: 1
            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: st.cur.name + (st.list.length ? "  " + (st.idx + 1) + "/" + st.list.length : "")
            font: Kirigami.Theme.smallFont
            elide: Text.ElideRight
        }
        PlasmaComponents.ToolButton {
            text: "▶"
            enabled: !bc.panel.busy && st.list.length > 1
            onClicked: bc.panel.act("avola-partner step " + st.which + " next")
            PlasmaComponents.ToolTip { text: i18n("Next partner colour") }
        }
    }

    Field { label: i18n("Bar icons")
        Seg {
            Layout.fillWidth: true
            options: [["text", i18n("Text colour")], ["accent", i18n("Accent")], ["partner", i18n("Partner")]]
            value: bc.j.icons
            enabledAll: !bc.panel.busy
            onPicked: (v) => bc.panel.act("avola-partner icons " + v)
        }
    }
    Stepper { which: "icons"; visible: bc.j.icons === "partner" }

    Field { label: i18n("Dock halo")
        Seg {
            Layout.fillWidth: true
            options: [["accent", i18n("Accent")], ["partner", i18n("Partner")]]
            value: bc.j.halo
            enabledAll: !bc.panel.busy && bc.j.haloSupported !== false
            onPicked: (v) => bc.panel.act("avola-partner halo " + v)
        }
    }
    Stepper { which: "halo"; visible: bc.j.halo === "partner" && bc.j.haloSupported !== false }
    PlasmaComponents.Label {
        visible: bc.j.haloSupported === false
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
        text: i18n("Runes keeps its own carved halo.")
        font: Kirigami.Theme.smallFont
        opacity: 0.6
        wrapMode: Text.WordWrap
    }
}
