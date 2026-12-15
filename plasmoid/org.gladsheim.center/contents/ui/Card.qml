// The dropped-down card: three columns (Markus's list, 2026-12-13; rearranged 2026-12-15).
//   left:   time, date, power buttons, calendar
//   middle: do not disturb, world clock
//   right:  media player, reminder
// Theme, layout, window buttons and the dock are in Gladsheim Settings; the system meters
// are their own widget; caffeine and tiling sit next to the clock in the bar.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: card
    property var app

    readonly property real gu: Kirigami.Units.gridUnit
    readonly property real gap: Kirigami.Units.largeSpacing

    Layout.minimumWidth: gu * 52
    Layout.preferredWidth: gu * 56
    Layout.minimumHeight: gu * 25
    Layout.preferredHeight: gu * 27

    // Hover tracking for "close when the mouse leaves"
    HoverHandler {
        onHoveredChanged: if (card.app) card.app.cardHovered = hovered
    }

    // Blocks refresh their state each time the card opens
    signal refresh()
    Connections {
        target: card.app
        function onExpandedChanged() { if (card.app.expanded) card.refresh(); }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: card.gap
        spacing: card.gap

        // --- Left: time + calendar -----------------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 19
            Layout.fillHeight: true
            spacing: card.gap

            RowLayout {
                Layout.fillWidth: true
                spacing: card.gap
                ColumnLayout {
                    spacing: 0
                    Layout.leftMargin: Kirigami.Units.smallSpacing
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        text: card.app ? Qt.formatTime(card.app.now, Qt.locale().timeFormat(Locale.ShortFormat)) : ""
                        font.pixelSize: card.gu * 2.6
                        font.weight: Font.Bold
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: card.app ? card.app.now.toLocaleDateString(Qt.locale(), Locale.LongFormat) : ""
                        opacity: 0.75
                        elide: Text.ElideRight
                    }
                }
                // Log out / restart / shut down at once (gladsheim-power)
                PowerBlock { app: card.app; card: card; Layout.alignment: Qt.AlignTop }
            }
            Tile {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Block { app: card.app; card: card; file: "CalendarBlock.qml"; what: "Calendar" }
            }
        }

        // --- Middle: do not disturb, world clock ----------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 18
            Layout.fillHeight: true
            spacing: card.gap

            Tile {
                Layout.fillWidth: true
                Block {
                    app: card.app; card: card; file: "DndBlock.qml"; what: "Do not disturb"
                    Layout.fillHeight: false
                }
            }
            Tile {
                title: "World clock"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Block { app: card.app; card: card; file: "WorldClockBlock.qml"; what: "World clock" }
            }
        }

        // --- Right: media player, reminder ---------------------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 17
            Layout.fillHeight: true
            spacing: card.gap

            Tile {
                title: "Playing"
                Layout.fillWidth: true
                Block {
                    app: card.app; card: card; file: "MediaBlock.qml"; what: "Media controls"
                    Layout.fillHeight: false
                }
            }
            Tile {
                title: "Reminder"
                Layout.fillWidth: true
                Layout.fillHeight: true
                ReminderBlock { app: card.app; card: card; Layout.fillWidth: true; Layout.fillHeight: true }
            }
        }
    }
}
