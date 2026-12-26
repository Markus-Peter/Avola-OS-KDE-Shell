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
        readonly property int linePx: Math.max(10, Math.round(height * 0.38))
        readonly property bool lit: mouse.containsMouse || (bar.app && bar.app.expanded)
        // as narrow as the text (Markus 2026-12-26: the clock took too much room on the laptop)
        readonly property bool stacked: !!bar.app && bar.app.stacked
        readonly property string time: bar.app ? Qt.formatTime(bar.app.now, Qt.locale().timeFormat(Locale.ShortFormat)) : ""
        readonly property string date: bar.app ? Qt.formatDate(bar.app.now, i18n("ddd d MMM")) : ""
        Layout.minimumWidth: Math.ceil((stacked ? column.implicitWidth : row.implicitWidth) + Kirigami.Units.gridUnit * 1.1)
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
            visible: !clock.stacked
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.Label {
                text: clock.time
                font.pixelSize: clock.linePx
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
            PlasmaComponents.Label { text: "·"; font.pixelSize: clock.linePx; opacity: 0.6 }
            PlasmaComponents.Label {
                text: clock.date
                font.pixelSize: clock.linePx
                opacity: 0.85
            }
        }

        ColumnLayout {
            id: column
            visible: clock.stacked
            anchors.centerIn: parent
            spacing: -Math.round(clock.height * 0.05)
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.time
                font.pixelSize: Math.max(9, Math.round(clock.height * 0.37))
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.date
                font.pixelSize: Math.max(8, Math.round(clock.height * 0.29))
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
