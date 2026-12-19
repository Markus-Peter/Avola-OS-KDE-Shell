// A round colour swatch (theme colour or accent). A surface swatch shows the surface with a
// thin ring and a small accent heart (Supernova contract section 10).
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmaComponents.ToolButton {
    id: sw
    property color fill: Kirigami.Theme.highlightColor
    property bool surface: false
    property color ring: "transparent"
    property color heart: "transparent"
    property string tip: ""
    property bool on: false            // the chosen one: a ring in the text colour
    background: Item {}
    implicitWidth: Kirigami.Units.gridUnit * 1.5
    implicitHeight: implicitWidth
    PlasmaComponents.ToolTip.text: sw.tip
    PlasmaComponents.ToolTip.visible: hovered && sw.tip !== ""
    contentItem: Rectangle {
        radius: width / 2
        color: sw.fill
        scale: sw.hovered ? 1.08 : 1
        border.width: sw.on ? 2 : (sw.surface ? 1 : 0)
        border.color: sw.on ? Kirigami.Theme.textColor : sw.ring
        Rectangle {
            visible: sw.surface
            anchors.centerIn: parent
            width: parent.width * 0.34
            height: width
            radius: width / 2
            color: sw.heart
        }
    }
}
