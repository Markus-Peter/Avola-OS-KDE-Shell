// A small heading inside a part of the menu: UPPER CASE, dimmed, with a line to the right.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

RowLayout {
    property string text
    Layout.fillWidth: true
    Layout.topMargin: Kirigami.Units.smallSpacing
    spacing: Kirigami.Units.smallSpacing
    PlasmaComponents.Label {
        text: parent.text.toUpperCase()
        font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92
        font.letterSpacing: 0.6
        opacity: 0.6
    }
    Rectangle {
        Layout.fillWidth: true
        height: 1
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
    }
}
