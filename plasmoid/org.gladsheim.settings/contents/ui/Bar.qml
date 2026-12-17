// In the bar: ◀ [Settings] ▶ in one pill. The arrows change only the theme
// colour (KDE's colour scheme via gladsheim-theme); dark/light stays.
// Tooltips: Plasma's own (ToolTipArea) – shown below the bar, one short line, never over the
// button and never in the way of a click (Markus 2026-12-17: Qt's ToolTip covered the arrow
// and the big widget tooltip hid the bar).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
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

        PlasmaCore.ToolTipArea {
            implicitWidth: b1.implicitWidth
            implicitHeight: b1.implicitHeight
            mainText: "Previous colour"
            PlasmaComponents.ToolButton {
                id: b1
                anchors.fill: parent
                icon.name: "go-previous"
                icon.color: Kirigami.Theme.highlightColor
                display: PlasmaComponents.AbstractButton.IconOnly
                text: "Previous theme colour"
                onClicked: bar.app.step(-1)
            }
        }
        PlasmaCore.ToolTipArea {
            implicitWidth: b2.implicitWidth
            implicitHeight: b2.implicitHeight
            mainText: "Settings"
            subText: bar.app ? bar.app.tipText : ""
            PlasmaComponents.ToolButton {
                id: b2
                anchors.fill: parent
                icon.name: "configure"
                icon.color: Kirigami.Theme.highlightColor
                text: "Settings"
                checked: bar.app && bar.app.expanded
                onClicked: bar.app.expanded = !bar.app.expanded
            }
        }
        PlasmaCore.ToolTipArea {
            implicitWidth: b3.implicitWidth
            implicitHeight: b3.implicitHeight
            mainText: "Next colour"
            PlasmaComponents.ToolButton {
                id: b3
                anchors.fill: parent
                icon.name: "go-next"
                icon.color: Kirigami.Theme.highlightColor
                display: PlasmaComponents.AbstractButton.IconOnly
                text: "Next theme colour"
                onClicked: bar.app.step(1)
            }
        }
    }
}
