// The dropped-down card: three columns.
//   left:   time, date, power buttons, calendar
//   middle: quick toggles, theme, reminder
//   right:  dock settings, system meters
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

        // --- Middle: toggles, theme, reminder ----------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 18
            Layout.fillHeight: true
            spacing: card.gap

            Tile {
                title: "Quick toggles"
                Layout.fillWidth: true
                TogglesBlock { app: card.app; card: card; Layout.fillWidth: true }
            }
            Tile {
                title: "Theme"
                Layout.fillWidth: true
                ThemeBlock { app: card.app; card: card; Layout.fillWidth: true }
            }
            Tile {
                title: "Reminder"
                Layout.fillWidth: true
                Layout.fillHeight: true
                ReminderBlock { app: card.app; card: card; Layout.fillWidth: true; Layout.fillHeight: true }
            }
        }

        // --- Right: dock settings + meters ------------------------------------------
        ColumnLayout {
            Layout.preferredWidth: card.gu * 16
            Layout.fillHeight: true
            spacing: card.gap

            // Media controls (MediaBlock.qml) wait here for later – Markus,
            // 2026-12-08: dock settings first.
            Tile {
                Layout.fillWidth: true
                Layout.fillHeight: true
                DockBlock { app: card.app; card: card; Layout.fillWidth: true; Layout.fillHeight: true }
            }
            Tile {
                title: "System"
                Layout.fillWidth: true
                Block { app: card.app; card: card; file: "MetersBlock.qml"; what: "System meters" }
            }
        }
    }
}
