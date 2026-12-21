// A small segmented switch (world clock header): one pill per choice, the chosen one filled.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: seg
    property var model: []
    property var tips: []
    property int current: 0
    property color accent: Kirigami.Theme.highlightColor
    signal picked(int index)
    implicitWidth: row.implicitWidth + 4
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.35)
    radius: height / 2
    color: "transparent"
    border.width: 1
    border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.25)
    Row {
        id: row
        anchors.centerIn: parent
        Repeater {
            model: seg.model
            Rectangle {
                id: pill
                required property string modelData
                required property int index
                readonly property bool on: index === seg.current
                width: label.implicitWidth + Kirigami.Units.largeSpacing * 1.6
                height: seg.height - 4
                radius: height / 2
                color: on ? Qt.rgba(seg.accent.r, seg.accent.g, seg.accent.b, 0.28)
                          : hover.hovered ? Qt.rgba(seg.accent.r, seg.accent.g, seg.accent.b, 0.12) : "transparent"
                PlasmaComponents.Label {
                    id: label
                    anchors.centerIn: parent
                    text: pill.modelData
                    font: Kirigami.Theme.smallFont
                    color: pill.on ? seg.accent : Kirigami.Theme.textColor
                    opacity: pill.on ? 1 : 0.75
                }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: seg.picked(pill.index) }
                PlasmaComponents.ToolTip { text: seg.tips[pill.index] || ""; visible: hover.hovered && text !== "" }
            }
        }
    }
}
