// Gladsheim Center – the middle of the top bar: caffeine · clock and date · tiling.
// Hovering the clock (or clicking it) drops down a wide card: do not disturb,
// calendar, world clock, media player, reminder and the power buttons – inspired
// by Caelestia's dashboard. (Theme, layout, window buttons and the dock live in
// Gladsheim Settings since 2026-12-15; the system meters are their own widget.)
//
// Buttons call the Gladsheim commands (gladsheim-caffeine, -tiling, -remind,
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
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through gladsheim-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))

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

    // --- Caffeine and tiling: shown in the bar, next to the clock ----------------
    property bool caffeine: false
    property string tiling: "off"            // on | off | missing
    function refreshToggles() {
        exec.run("gladsheim-caffeine status", (code, out) => root.caffeine = out.trim() === "on");
        exec.run("gladsheim-tiling status", (code, out) => {
            const s = out.trim();
            root.tiling = (s === "on" || s === "off") ? s : "missing";
        });
    }
    function toggleCaffeine() {
        caffeine = !caffeine;                // show it at once
        exec.run("gladsheim-caffeine " + (caffeine ? "on" : "off"), () => refreshToggles());
    }
    function toggleTiling() {
        if (tiling === "missing") return;
        tiling = tiling === "on" ? "off" : "on";
        exec.run("gladsheim-tiling " + tiling, () => refreshToggles());
    }
    Component.onCompleted: refreshToggles()
    // caffeine can also end elsewhere (gladsheim-caffeine off in a terminal)
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.refreshToggles() }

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
            if (!root.barHovered && !root.cardHovered && !root.keepOpen) root.expanded = false;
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
