// Do not disturb at the top of the card: KDE's own switch (DndToggle) and what it does.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

RowLayout {
    property var app
    property var card
    spacing: Kirigami.Units.largeSpacing
    DndToggle { id: dnd }
    ColumnLayout {
        spacing: 0
        Layout.fillWidth: true
        PlasmaComponents.Label { text: "Do not disturb"; font.weight: Font.DemiBold }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: dnd.checked ? "On – notifications are hidden" : "Off"
            opacity: 0.7
            elide: Text.ElideRight
        }
    }
}
