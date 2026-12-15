// In the bar: ◀ [Settings] ▶ in one pill. The arrows change only the theme
// colour (KDE's colour scheme via gladsheim-theme); dark/light stays.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: bar
    property var app

    Layout.minimumWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
    Layout.preferredWidth: Layout.minimumWidth
    Layout.fillHeight: true

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Math.round(parent.height * 0.12)
        anchors.bottomMargin: anchors.topMargin
        radius: height / 2
        color: Kirigami.Theme.highlightColor
        opacity: (hover.hovered || (bar.app && bar.app.expanded)) ? 0.35 : 0.12
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
    HoverHandler { id: hover }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 0

        PlasmaComponents.ToolButton {
            icon.name: "go-previous"
            icon.color: Kirigami.Theme.highlightColor
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "Previous theme colour"
            onClicked: bar.app.step(-1)
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
        PlasmaComponents.ToolButton {
            icon.name: "configure"
            icon.color: Kirigami.Theme.highlightColor
            text: "Settings"
            checked: bar.app && bar.app.expanded
            onClicked: bar.app.expanded = !bar.app.expanded
        }
        PlasmaComponents.ToolButton {
            icon.name: "go-next"
            icon.color: Kirigami.Theme.highlightColor
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "Next theme colour"
            onClicked: bar.app.step(1)
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
    }
}
