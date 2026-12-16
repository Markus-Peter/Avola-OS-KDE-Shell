// Gladsheim Terminal Table – bottom-right corner (top layout) or before the tray (bottom
// layout). One button per terminal type this machine has (`gladsheim-terminal types`):
// Terminal shows/hides KDE's Yakuake on the right half; Claude (and, with LM Studio, Claude
// local + local AI chat) always opens a NEW tab of that type. Clicking elsewhere hides the
// terminal; tabs keep running. Size, place, hiding, tabs, "+" and F12 are Yakuake's own
// settings – see docs/terminal-table.md.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Exec { id: exec }

    // [{id, label, icon}] – starts with Terminal + Claude, then whatever the machine has
    property var types: [
        { id: "terminal", label: "Terminal", icon: "utilities-terminal" },
        { id: "claude", label: "Claude", icon: "applications-development" }
    ]
    property string error: ""

    // Button-only widget: the buttons ARE the full representation, shown in the panel.
    // With only a compactRepresentation, Plasma 6.8 creates no item at all (seen in the VM
    // 2026-12-16: the widget got a 24 px slot and stayed empty).
    preferredRepresentation: fullRepresentation
    toolTipMainText: "Terminal table"
    toolTipSubText: error || "Terminal shows or hides the terminal; the other buttons open a new tab."

    function load() {
        exec.run("gladsheim-terminal types", function (code, out) {
            if (code !== 0) return;
            const t = out.trim().split("\n").filter(l => l).map(function (l) {
                const p = l.split("\t");
                return { id: p[0], label: p[1] || p[0], icon: p[2] || "utilities-terminal" };
            });
            if (t.length) root.types = t;
        });
    }
    function open(id) {
        exec.run("gladsheim-terminal open " + id, function (code, out, err) {
            root.error = code === 0 ? "" : (err.trim() || "Could not open the terminal");
        });
    }
    Component.onCompleted: load()
    // LM Studio may get installed later
    Timer { interval: 10 * 60 * 1000; running: true; repeat: true; onTriggered: root.load() }

    fullRepresentation: RowLayout {
        spacing: 0
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Repeater {
            model: root.types
            delegate: MouseArea {
                id: btn
                required property var modelData
                hoverEnabled: true
                Layout.fillHeight: true
                Layout.preferredWidth: height
                Layout.minimumWidth: Kirigami.Units.iconSizes.medium
                onClicked: root.open(modelData.id)
                Kirigami.Icon {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    source: btn.modelData.icon
                    active: btn.containsMouse
                }
            }
        }
    }
}
