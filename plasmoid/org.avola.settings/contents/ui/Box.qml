// One block of the panel: a titled, rounded tile. Content goes inside.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: box
    property string title
    property string icon
    default property alias content: inner.data

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + Kirigami.Units.smallSpacing * 3
    radius: Kirigami.Units.cornerRadius
    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing * 1.5
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon {
                source: box.icon
                color: Kirigami.Theme.highlightColor
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small * 0.85
                Layout.preferredHeight: Kirigami.Units.iconSizes.small * 0.85
                visible: box.icon !== ""
            }
            PlasmaComponents.Label {
                text: box.title
                font.weight: Font.DemiBold
            }
        }
        ColumnLayout {
            id: inner
            Layout.fillWidth: true
            spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
        }
    }
}
