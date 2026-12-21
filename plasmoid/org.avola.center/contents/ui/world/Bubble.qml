// A round city bubble: names, time (bold), difference / "here"; your place in the partner colour
// (with a halo in Glow); a red × while places are being removed.
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: bub
    property var group                 // { time, note, here, members: [items] }
    property var pal
    property bool editing: false
    property real r: 30
    signal remove(int index)
    width: r * 2
    height: r * 2
    readonly property color tone: group && group.here ? pal.own : pal.ink

    // Glow: a soft halo around your place
    Repeater {
        model: bub.pal && bub.pal.glow && bub.group && bub.group.here ? 6 : 0
        Rectangle {
            required property int index
            anchors.centerIn: parent
            width: bub.width + (index + 1) * bub.r * 0.12
            height: width
            radius: width / 2
            color: Qt.rgba(bub.pal.own.r, bub.pal.own.g, bub.pal.own.b, 0.045)
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: bub.pal ? bub.pal.bubble : "black"
        border.width: bub.group && bub.group.here ? 2 : 1.2
        border.color: bub.group && bub.group.here ? bub.pal.own : bub.pal.bubbleRing
    }
    Column {
        anchors.centerIn: parent
        width: bub.width * 0.9
        Repeater {
            model: bub.group ? bub.group.members.slice(0, 2) : []
            PlasmaComponents.Label {
                required property var modelData
                required property int index
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: index === 1 && bub.group.members.length > 2 ? modelData.name + " +" + (bub.group.members.length - 2) : modelData.name
                color: bub.tone
                font.pixelSize: Math.max(8, bub.r * 0.27)
            }
        }
        PlasmaComponents.Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: bub.group ? bub.group.time : ""
            color: bub.tone
            font.pixelSize: Math.max(10, bub.r * 0.38)
            font.weight: Font.Bold
        }
        PlasmaComponents.Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: bub.group ? bub.group.note : ""
            color: bub.group && bub.group.here ? bub.pal.own : bub.pal.dim
            font.pixelSize: Math.max(7, bub.r * 0.23)
        }
    }
    // ×: remove this place
    Rectangle {
        visible: bub.editing
        width: Math.max(16, bub.r * 0.5)
        height: width
        radius: width / 2
        x: bub.width * 0.85 - width / 2
        y: bub.height * 0.15 - height / 2
        color: Kirigami.Theme.negativeTextColor
        PlasmaComponents.Label { anchors.centerIn: parent; text: "×"; color: "white"; font.bold: true }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: bub.remove(bub.group.members[0].index) }
    }
}
