// A small round button for the world clock header (+ add, ✎ remove); filled while it is on.
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: b
    property string glyph: "+"
    property string tip: ""
    property bool on: false
    property color accent: Kirigami.Theme.highlightColor
    signal clicked()
    implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.35)
    implicitHeight: implicitWidth
    radius: width / 2
    opacity: enabled ? 1 : 0.4
    color: on ? Qt.rgba(accent.r, accent.g, accent.b, 0.28) : hover.hovered ? Qt.rgba(accent.r, accent.g, accent.b, 0.12) : "transparent"
    border.width: 1
    border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.25)
    PlasmaComponents.Label {
        anchors.centerIn: parent
        text: b.glyph
        color: b.on || b.glyph === "+" ? b.accent : Kirigami.Theme.textColor
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: if (b.enabled) b.clicked() }
    PlasmaComponents.ToolTip { text: b.tip; visible: hover.hovered && text !== "" }
}
