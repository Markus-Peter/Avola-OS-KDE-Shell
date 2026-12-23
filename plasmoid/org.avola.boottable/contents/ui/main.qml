// Avola Boot Table – bottom-left corner (top layout) or after the workspaces (bottom
// layout). One button: opens the Bootc Image Switcher (repo Markus-Peter/Linux-Apps) on the
// left half, above the button. A dot shows when a newer image is ready (or one is already
// waiting for the next start). Everything else is the switcher app's job.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import QtQuick.Window
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Exec { id: exec }

    property bool installed: true
    property bool ready: false       // newer image in the registry
    property bool waiting: false     // an image is staged for the next start
    property string checkedText: ""
    property string checkError: ""  // the switcher could not check (e.g. running image not configured)

    // Button-only widget: the buttons ARE the full representation, shown in the panel.
    // With only a compactRepresentation, Plasma 6.8 creates no item at all (seen in the VM
    // 2026-12-16: the widget got a 24 px slot and stayed empty).
    preferredRepresentation: fullRepresentation
    toolTipMainText: i18n("System images")
    toolTipSubText: !installed ? i18n("The Bootc Image Switcher is not installed.")
        : checkError ? i18n("Could not check for updates: %1.", checkError)
        : waiting ? i18n("A newer image starts with the next boot.")
        : ready ? i18n("A newer image is ready.")
        : i18n("Keep, lock, update or switch the system image.") + (checkedText ? "\n" + checkedText : "")

    function check() {
        exec.run("avola-boottable check", function (code, out) {
            let r = {};
            try { r = JSON.parse(out); } catch (e) { return; }
            root.installed = !r.missing;
            root.ready = !!r.ready;
            root.waiting = !!r.staged;
            root.checkError = r.error ? String(r.error) : "";
            root.checkedText = r.checked ? i18n("Checked %1", new Date(r.checked * 1000).toLocaleString(Qt.locale(), Locale.ShortFormat)) : "";
        });
    }
    Timer { interval: 3600 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.check() }

    // The left half of the free screen area (between the bars), with a small gap.
    function open() {
        // Plasma 6 names it availableRelativeScreenRect (relative to the screen); fall back
        // to the whole screen if the panel can't tell (still placed by KWin's rule).
        const c = Plasmoid.containment;
        const sg = c && c.screenGeometry && c.screenGeometry.width > 0 ? c.screenGeometry
                 : Qt.rect(Screen.virtualX, Screen.virtualY, Screen.width, Screen.height);
        const rr = c ? (c.availableRelativeScreenRect || c.availableScreenRect) : null;
        const ar = rr && rr.width > 0 ? rr : Qt.rect(0, 0, sg.width, sg.height);
        const gap = Kirigami.Units.largeSpacing;
        const x = Math.round(sg.x + ar.x + gap), y = Math.round(sg.y + ar.y + gap);
        const w = Math.round(ar.width / 2 - 1.5 * gap), h = Math.round(ar.height - 2 * gap);
        exec.run(["avola-boottable open", x, y, w, h].join(" "), function () {});
        // after the window closes the user may have changed something: look again soon
        recheck.restart();
    }
    Timer { id: recheck; interval: 60 * 1000; onTriggered: root.check() }

    fullRepresentation: MouseArea {
        id: button
        hoverEnabled: true
        onClicked: root.open()
        Layout.minimumWidth: Kirigami.Units.iconSizes.medium
        Layout.preferredWidth: height

        Kirigami.Icon {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            source: "io.github.markuspeter.BootcImageSwitcher"     // three stacked discs, the desktop's colours
            fallback: "system-software-update"
            active: button.containsMouse
            opacity: root.installed ? 1 : 0.4
        }
        // the dot: the desktop's highlight colour, never hard-coded
        Rectangle {
            visible: root.installed && (root.ready || root.waiting)
            width: Math.round(parent.height * 0.28)
            height: width
            radius: width / 2
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Kirigami.Units.smallSpacing / 2
            color: Kirigami.Theme.highlightColor
            border.width: 1
            border.color: Kirigami.Theme.backgroundColor
        }
    }
}
