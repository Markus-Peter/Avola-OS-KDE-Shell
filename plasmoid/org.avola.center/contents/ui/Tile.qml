// A rounded, lightly tinted block with an optional title.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: tile
    property string title: ""
    default property alias content: body.data

    radius: (Kirigami.Units.cornerRadius || 5) * 2
    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)
    border.width: 1
    border.color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.25)

    implicitHeight: column.implicitHeight + Kirigami.Units.largeSpacing * 2
    implicitWidth: column.implicitWidth + Kirigami.Units.largeSpacing * 2

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing * 2

        PlasmaComponents.Label {
            visible: tile.title !== ""
            text: tile.title
            font.weight: Font.DemiBold
            opacity: 0.7
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.smallSpacing
        }
    }
}
