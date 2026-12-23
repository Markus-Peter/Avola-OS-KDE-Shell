// The dropped-down card: three columns (Markus's list, 2026-12-13; rearranged 2026-12-15).
//   left:   time, date, power buttons, calendar
//   middle: do not disturb, world clock
//   right:  media player, reminder
// Theme, layout, window buttons and the dock are in Avola Settings; the system meters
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

    // wider and taller since 2026-12-23 (Markus): the world clock fits 8 watches (V3, 4 × 2) and
    // its frame has the map's proportion (V2: the 2 : 1 map with a row of bubbles above and below,
    // filling the height with the same small border as at the sides – column 32 gu)
    Layout.minimumWidth: gu * 62
    Layout.preferredWidth: gu * 69
    Layout.minimumHeight: gu * 28
    Layout.preferredHeight: gu * 30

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

    // The pin (Pin.qml): stays open, also when the mouse leaves
    Pin {
        app: card.app
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Kirigami.Units.smallSpacing
        z: 10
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
                // (log out / restart / shut down moved to the Avola menu, 2026-12-19)
            }
            Tile {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Block { app: card.app; card: card; file: "CalendarBlock.qml"; what: i18n("Calendar") }
            }
        }

        // --- Middle: world clock (Do not disturb moved to the Avola menu, 2026-12-19) ---
        ColumnLayout {
            Layout.preferredWidth: card.gu * 32
            Layout.fillHeight: true
            spacing: card.gap

            Tile {
                title: i18n("World clock")
                Layout.fillWidth: true
                Layout.fillHeight: true
                Block { app: card.app; card: card; file: "WorldClockBlock.qml"; what: i18n("World clock") }
            }
        }

        // --- Right: media player, reminder ---------------------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 16
            Layout.fillHeight: true
            spacing: card.gap

            Tile {
                title: i18n("Playing")
                Layout.fillWidth: true
                Block {
                    app: card.app; card: card; file: "MediaBlock.qml"; what: i18n("Media controls")
                    Layout.fillHeight: false
                }
            }
            Tile {
                title: i18n("Reminder")
                Layout.fillWidth: true
                Layout.fillHeight: true
                ReminderBlock { app: card.app; card: card; Layout.fillWidth: true; Layout.fillHeight: true }
            }
        }
    }
}
