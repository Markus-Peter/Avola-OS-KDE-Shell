// Avola Center – the middle of the top bar: caffeine · clock and date · tiling.
// Hovering the clock (or clicking it) drops down a wide card: do not disturb,
// calendar, world clock, media player, reminder and the power buttons – inspired
// by Caelestia's dashboard. (Theme, layout, window buttons and the dock live in
// Avola Settings since 2026-12-15; the system meters are their own widget.)
//
// Buttons call the Avola commands (avola-caffeine, -tiling, -remind,
// -power), so everything also works from a terminal.
// Each block of the card is its own file, loaded with a Loader: a block whose
// Plasma module is missing or changed shows a note instead of breaking the
// whole widget.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    // The pin in the opened panel (Pin.qml): KDE's own "keep open" switch, kept in the config
    property bool pinned: Plasmoid.configuration.pin
    onPinnedChanged: if (Plasmoid.configuration.pin !== pinned) Plasmoid.configuration.pin = pinned
    hideOnWindowDeactivate: !pinned
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through avola-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))
    // Pill roundness (Settings → Panels): share of a full round end, 0 = square, 1 = round
    readonly property real pillRound: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))

    // Time above the date, or both in one line (Avola settings → In the bar → Clock)
    readonly property bool stacked: (Plasmoid.configuration.clockStyle || "stack") !== "line"

    // --- Time, shared by bar and card --------------------------------------
    property date now: new Date()
    property date today: new Date()          // changes once a day (calendar)
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.now = new Date();
            if (root.now.toDateString() !== root.today.toDateString()) {
                root.today = root.now;
            }
        }
    }

    // --- Commands ------------------------------------------------------------
    Exec { id: execSource }
    readonly property var exec: execSource

    // Caffeine, tiling, Do not disturb and the power buttons moved to the Avola menu
    // (Avola Settings) on 2026-12-19.

    // Shell-quote one argument
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }

    // --- Open on hover, close when the mouse has left bar and card --------------
    property bool barHovered: false
    property bool cardHovered: false
    property bool keepOpen: false            // a text field in the card is being typed in
    property double openedAt: 0

    onBarHoveredChanged: {
        if (barHovered) { closeTimer.stop(); openTimer.restart(); }
        else { openTimer.stop(); closeTimer.restart(); }
    }
    onCardHoveredChanged: cardHovered ? closeTimer.stop() : closeTimer.restart()
    // Arrow function: Qt deprecates the implicitly injected "expanded" parameter
    onExpandedChanged: () => {
        if (root.expanded) { root.openedAt = Date.now(); }
        else { root.keepOpen = false; root.cardHovered = false; }
    }

    Timer {
        id: openTimer
        interval: 180
        onTriggered: if (root.barHovered) root.expanded = true
    }
    Timer {
        id: closeTimer
        interval: 450
        onTriggered: {
            if (!root.barHovered && !root.cardHovered && !root.keepOpen && !root.pinned) root.expanded = false;
        }
    }

    // A click right after the hover opened the card must not close it again
    function clicked() {
        if (expanded && Date.now() - openedAt < 800) return;
        expanded = !expanded;
    }

    // No tooltip: hovering opens the card instead
    toolTipMainText: ""
    toolTipSubText: ""

    preferredRepresentation: compactRepresentation
    compactRepresentation: Clock { app: root }
    fullRepresentation: Card { app: root }
}
