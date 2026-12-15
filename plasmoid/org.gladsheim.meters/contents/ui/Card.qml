// One resource: graph on the left; name, device, value pills and "Details ›" on the right.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: card
    property var app
    property string title
    property string device
    property var series: []
    property real max: 0
    property var pills: []          // [[label, value], …]

    Layout.fillWidth: true
    implicitHeight: Kirigami.Units.gridUnit * 6
    radius: Kirigami.Units.cornerRadius * 2
    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Graph {
            Layout.fillHeight: true
            Layout.preferredWidth: card.width * 0.48
            series: card.series
            max: card.max
            tick: card.app.tick
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2
            PlasmaComponents.Label { text: card.title; font.weight: Font.DemiBold }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: card.device
                visible: text !== ""
                elide: Text.ElideRight
                opacity: 0.7
                font: Kirigami.Theme.smallFont
            }
            Flow {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Repeater {
                    model: card.pills
                    Rectangle {
                        required property var modelData
                        radius: height / 2
                        color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.18)
                        implicitWidth: pill.implicitWidth + Kirigami.Units.largeSpacing * 2
                        implicitHeight: pill.implicitHeight + 4
                        PlasmaComponents.Label {
                            id: pill
                            anchors.centerIn: parent
                            text: (modelData[0] ? modelData[0] + " " : "") + modelData[1]
                            font: Kirigami.Theme.smallFont
                        }
                    }
                }
            }
            Item { Layout.fillHeight: true }
            PlasmaComponents.ToolButton {
                Layout.alignment: Qt.AlignRight
                text: "Details ›"
                onClicked: card.app.openSystemMonitor()
            }
        }
    }
}
