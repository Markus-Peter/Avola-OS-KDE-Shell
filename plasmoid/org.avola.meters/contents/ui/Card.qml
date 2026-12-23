// One resource, compact (Markus 2026-12-22, in the spirit of COSMIC's System Monitor, in the theme's colours):
// the name with the device, value pills in a row (the first in the accent), the graph across the whole card
// under them (2026-12-23: no values column beside it – the graph gets that room), and a last line with the
// busiest app (or another note) and "Details ›" (KDE's System Monitor). Content placed inside the card
// (`extra`) goes below, full width – the CPU's core list.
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
    property var pills: []              // [text, …] – the first one lit in the accent
    property string note: ""            // the last line, left: busiest app, address …
    property string fold: ""            // a fold link in the last line ("▾ 20 cores"), empty = none
    signal foldClicked()
    property real rowHeight: 0          // name + values + graph together (Panel: from the card's width)
    default property alias extra: more.data

    readonly property real gu: Kirigami.Units.gridUnit
    readonly property color ink: Kirigami.Theme.textColor
    readonly property color acc: Kirigami.Theme.highlightColor

    Layout.fillWidth: true
    Layout.fillHeight: true             // cards side by side are equally high
    implicitHeight: col.implicitHeight + Kirigami.Units.smallSpacing * 2
    radius: Kirigami.Units.cornerRadius * 1.5
    color: Qt.rgba(ink.r, ink.g, ink.b, 0.05)
    border.width: 1
    border.color: Qt.rgba(ink.r, ink.g, ink.b, 0.09)

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: 3

        // name and device, then the values in a row (they wrap when the card is narrow) – the graph gets the
        // whole width and the rest of the height under them (Markus 2026-12-23: no empty values column)
        RowLayout {
            id: titleRow
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            PlasmaComponents.Label { text: card.title; font.weight: Font.DemiBold }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: card.device !== ""
                text: card.device
                elide: Text.ElideRight
                opacity: 0.6
                font: Kirigami.Theme.smallFont
            }
        }
        Flow {
            id: pillRow
            Layout.fillWidth: true
            spacing: 3
            Repeater {
                model: card.pills
                Rectangle {
                    required property var modelData
                    required property int index
                    radius: height / 2
                    color: index === 0 ? Qt.rgba(card.acc.r, card.acc.g, card.acc.b, 0.25)
                                       : Qt.rgba(card.ink.r, card.ink.g, card.ink.b, 0.09)
                    implicitWidth: pill.implicitWidth + Kirigami.Units.smallSpacing * 3
                    implicitHeight: pill.implicitHeight + 2
                    PlasmaComponents.Label {
                        id: pill
                        anchors.centerIn: parent
                        text: modelData
                        font: Kirigami.Theme.smallFont
                    }
                }
            }
        }
        // the graph: the whole width; the card keeps the height the panel gives it (rowHeight), the graph
        // takes what the name and the values leave
        Graph {
            visible: card.series.length > 0          // the battery has no history: no empty graph
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(card.gu * 4.5, card.rowHeight > 0
                ? card.rowHeight - titleRow.implicitHeight - pillRow.implicitHeight - col.spacing * 2
                : card.gu * 6)
            series: card.series
            max: card.max
            tick: card.app.tick
        }
        // the last line across the whole card: busiest app or a note, the fold link, "Details ›"
        Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(card.ink.r, card.ink.g, card.ink.b, 0.1) }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: -2
            spacing: Kirigami.Units.smallSpacing
            PlasmaComponents.Label {
                visible: card.fold !== ""
                text: card.fold
                color: card.acc
                font: Kirigami.Theme.smallFont
                TapHandler { onTapped: card.foldClicked() }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: card.note
                elide: Text.ElideRight
                opacity: 0.75
                font: Kirigami.Theme.smallFont
            }
            PlasmaComponents.Label {
                text: i18n("Details ›")
                color: card.acc
                font: Kirigami.Theme.smallFont
                TapHandler { onTapped: card.app.openSystemMonitor() }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
        }
        ColumnLayout {
            id: more
            Layout.fillWidth: true
            visible: children.length > 0
            spacing: 2
        }
    }
}
