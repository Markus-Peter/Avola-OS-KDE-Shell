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
            radius: height / 2 * (bar.app ? bar.app.pillRound : 1)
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
                text: bar.app ? Qt.formatDate(bar.app.now, i18n("ddd d MMM")) : ""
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
}
