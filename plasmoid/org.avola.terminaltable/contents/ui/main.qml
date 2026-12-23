// Avola Terminal Table – bottom-right corner (top layout) or before the tray (bottom
// layout). One button per terminal type this machine has (`avola-terminal types`):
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
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through avola-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))
    // Pill roundness (Settings → Panels): share of a full round end, 0 = square, 1 = round
    readonly property real pillRound: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))

    Exec { id: exec }

    // The buttons in the colour of the bar icons (Avola settings → Desktop → Colours in the bar:
    // text colour, accent or partner – avola-partner), drawn as Avola's own line icons like the
    // Avola menu's (Markus 2026-12-21). avola-partner writes colourStamp when it changes.
    property string iconMode: "text"
    property string iconHex: ""
    readonly property color buttonColour: iconMode === "accent" ? Kirigami.Theme.highlightColor
        : (iconMode === "partner" && iconHex) ? iconHex : Kirigami.Theme.textColor
    function refreshColours() {
        exec.run("avola-partner json", function (code, out) {
            let j = null;
            try { j = JSON.parse(out); } catch (e) { return; }
            root.iconMode = j.icons || "text";
            root.iconHex = j.iconsColour || "";
        });
    }
    readonly property int colourStamp: Plasmoid.configuration.colourStamp || 0
    onColourStampChanged: refreshColours()
    readonly property var glyphs: ({ "terminal": "terminal", "claude": "code", "claude-local": "server", "lms-chat": "chat" })

    // [{id, label, icon}] – starts with Terminal + Claude, then whatever the machine has
    property var types: [
        { id: "terminal", label: i18n("Terminal"), icon: "utilities-terminal" },
        { id: "claude", label: "Claude", icon: "applications-development" }
    ]
    property string error: ""

    // Button-only widget: the buttons ARE the full representation, shown in the panel.
    // With only a compactRepresentation, Plasma 6.8 creates no item at all (seen in the VM
    // 2026-12-16: the widget got a 24 px slot and stayed empty).
    preferredRepresentation: fullRepresentation
    toolTipMainText: i18n("Terminal table")
    toolTipSubText: error || i18n("Terminal shows or hides the terminal; the other buttons open a new tab.")

    function load() {
        exec.run("avola-terminal types", function (code, out) {
            if (code !== 0) return;
            const t = out.trim().split("\n").filter(l => l).map(function (l) {
                const p = l.split("\t");
                return { id: p[0], label: p[1] || p[0], icon: p[2] || "utilities-terminal" };
            });
            if (t.length) root.types = t;
        });
    }
    function open(id) {
        exec.run("avola-terminal open " + id, function (code, out, err) {
            root.error = code === 0 ? "" : (err.trim() || i18n("Could not open the terminal"));
        });
    }
    Component.onCompleted: { load(); refreshColours(); }
    // LM Studio may get installed later
    Timer { interval: 10 * 60 * 1000; running: true; repeat: true; onTriggered: root.load() }

    // The buttons sit on one pill like the other bar widgets; icon size and pill strength
    // follow Settings → Bar ("Button size", "Button strength")
    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth
        Layout.preferredWidth: row.implicitWidth
        Layout.fillHeight: true
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: Math.round(parent.height * 0.12)
            anchors.bottomMargin: anchors.topMargin
            radius: height / 2 * root.pillRound
            color: Kirigami.Theme.highlightColor
            opacity: pillHover.hovered ? Math.min(1, root.pillOpacity + 0.23) : root.pillOpacity
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
        HoverHandler { id: pillHover }
        RowLayout {
            id: row
            anchors.fill: parent
            spacing: 0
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
                    Glyph {
                        anchors.centerIn: parent
                        width: Math.max(Math.round(btn.height * root.iconScale), Kirigami.Units.iconSizes.small)
                        height: width
                        name: root.glyphs[btn.modelData.id] || "terminal"
                        color: root.buttonColour
                        opacity: btn.containsMouse ? 1 : 0.9
                    }
                }
            }
        }
    }
}
