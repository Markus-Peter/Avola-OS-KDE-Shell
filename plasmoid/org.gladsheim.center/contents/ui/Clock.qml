// In the bar: caffeine · the pill with time and date · tiling (Markus 2026-12-13).
// Hovering the pill opens the card; the two round icons only switch, they don't open it.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

RowLayout {
    id: bar
    property var app
    spacing: Kirigami.Units.smallSpacing

    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.fillHeight: true

    component BarIcon: Item {
        id: bi
        property string glyph
        property string tip
        property bool on: false
        property bool available: true
        signal clicked()
        Layout.fillHeight: true
        Layout.preferredWidth: height
        Rectangle {
            anchors.centerIn: parent
            width: parent.height * 0.9; height: width; radius: width / 2
            color: Kirigami.Theme.highlightColor
            opacity: !bar.app ? 0 : (bi.on ? Math.min(1, bar.app.pillOpacity + 0.33)
                     : (m.containsMouse ? Math.min(1, bar.app.pillOpacity + 0.08) : 0))
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
        // Glyph size = the "Button size" setting (default 70 % of the bar; was a fixed 50 %,
        // too small on a slim bar – Markus 2026-12-17); the bar height is KDE's panel setting
        Glyph {
            anchors.centerIn: parent
            width: Math.max(parent.height * (bar.app ? bar.app.iconScale : 0.7), Kirigami.Units.iconSizes.small); height: width
            name: bi.glyph
            color: Kirigami.Theme.textColor
            opacity: bi.available ? 1 : 0.4
        }
        // Plasma's own tooltip (below the bar, never over the icon); the MouseArea sits inside
        // it so the hover reaches both
        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: bi.tip
            MouseArea {
                id: m
                anchors.fill: parent
                hoverEnabled: true
                onClicked: bi.clicked()
            }
        }
    }

    BarIcon {
        glyph: bar.app && bar.app.caffeine ? "cup-full" : "cup-empty"
        on: !!bar.app && bar.app.caffeine
        tip: bar.app && bar.app.caffeine ? "Caffeine on – the screen stays on (click: off)" : "Caffeine off (click: keep the screen on)"
        onClicked: bar.app.toggleCaffeine()
    }

    Item {
        id: clock
        readonly property bool lit: mouse.containsMouse || (bar.app && bar.app.expanded)
        Layout.minimumWidth: Math.max(row.implicitWidth + Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 11)
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: Math.round(parent.height * 0.12)
            anchors.bottomMargin: anchors.topMargin
            radius: height / 2
            color: Kirigami.Theme.highlightColor
            opacity: !bar.app ? 0.12 : (clock.lit ? Math.min(1, bar.app.pillOpacity + 0.23) : bar.app.pillOpacity)
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing * 2

            PlasmaComponents.Label {
                text: bar.app ? Qt.formatTime(bar.app.now, Qt.locale().timeFormat(Locale.ShortFormat)) : ""
                font.weight: Font.Bold
            }
            PlasmaComponents.Label { text: "·"; opacity: 0.6 }
            PlasmaComponents.Label {
                text: bar.app ? Qt.formatDate(bar.app.now, "ddd d MMM") : ""
                opacity: 0.85
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: if (bar.app) bar.app.barHovered = containsMouse
            onClicked: if (bar.app) bar.app.clicked()
        }
    }

    BarIcon {
        glyph: bar.app && bar.app.tiling === "on" ? "tile" : "float"
        on: !!bar.app && bar.app.tiling === "on"
        available: !bar.app || bar.app.tiling !== "missing"
        tip: !bar.app ? "" : bar.app.tiling === "on" ? "Tiling on – windows side by side (click: off)"
           : bar.app.tiling === "off" ? "Tiling off – windows float (click: on)" : "Tiling not installed (Kröhnkite)"
        onClicked: bar.app.toggleTiling()
    }
}
