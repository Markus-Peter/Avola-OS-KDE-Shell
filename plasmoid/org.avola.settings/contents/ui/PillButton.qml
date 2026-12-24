// A button of the menu with the desktop's roundness (Avola settings → Desktop → Roundness,
// avola-dock buttons radius → this widget's buttonRadius): 0 = square … 100 = round ends.
// Plasma's own button with only the background swapped: lit when checked or pressed.
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmaComponents.Button {
    id: b
    property bool accent: false        // a main action (Use, Download): lit like a checked button
    readonly property real round: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))
    readonly property bool lit: checked || accent || down
    // Room for the round ends (Markus 2026-12-25, seen first in PLUG). Plasma's button takes its margins from its own
    // background; with ours in its place they are 0 and the text touched the border. Square buttons need less at the sides.
    property bool tight: false         // little room (the theme cards): narrower margins
    leftPadding: display === PlasmaComponents.AbstractButton.IconOnly ? topPadding
               : Math.round(Kirigami.Units.gridUnit * (tight ? 0.35 : 0.4 + 0.3 * round))
    rightPadding: leftPadding
    topPadding: Math.round(Kirigami.Units.smallSpacing * (tight ? 0.75 : 1.25))
    bottomPadding: topPadding
    background: Rectangle {
        radius: Math.min(width, height) / 2 * b.round
        color: b.lit ? Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, b.down ? 0.5 : 0.32)
             : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, b.hovered ? 0.12 : 0.06)
        border.width: 1
        border.color: b.lit ? Kirigami.Theme.highlightColor
                    : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, b.visualFocus ? 0.5 : 0.14)
        opacity: b.enabled ? 1 : 0.5
    }
}
