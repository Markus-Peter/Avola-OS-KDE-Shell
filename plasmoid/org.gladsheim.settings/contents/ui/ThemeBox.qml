// Theme: KDE original or a downloaded theme with colour presets (Supernova …), its two
// sliders (glow/shadow, transparency) and Unlock / Lock for an own colour mix.
// Everything runs `gladsheim-colours …` (see bin/gladsheim-colours); the ◀ ▶ arrows and
// the swatches in "Theme colour" step through the active theme's presets.
import QtQuick
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Box {
    id: tb
    property var panel
    title: "Theme"
    icon: "preferences-desktop-theme-global"

    property var st: ({ theme: "kde", themes: ["kde"], controls: ["mode", "windows"], presets: [],
                        colours: {}, unlocked: false, glow: 50, transparency: 20, groups: {} })
    // Markus 2026-12-15: a theme's controls show only while that theme is selected –
    // every theme lists its own (gladsheim-colours status → controls)
    function has(c) { return (st.controls || []).indexOf(c) >= 0; }
    property var pal: ({})
    property string role: "a"          // the group being recoloured
    property string lockStep: ""       // "" | "ask" | "name"
    readonly property bool container: st.theme !== "kde"
    readonly property var current: (st.presets || []).find(p => p.id === st.preset) || null

    function refresh() {
        panel.app.exec.run("gladsheim-colours status", (code, out) => {
            try { tb.st = JSON.parse(out); } catch (e) { return; }
            glowSlider.value = tb.st.glow;
            seeSlider.value = tb.st.transparency;
            if (!tb.st.unlocked) tb.lockStep = "";
            if (tb.st.unlocked)
                panel.app.exec.run("gladsheim-colours palette", (c2, o2) => {
                    try { tb.pal = JSON.parse(o2); } catch (e) {}
                });
        });
    }
    function run(cmd) { panel.act(cmd); }
    function label(t) { return t === "kde" ? "KDE original" : t.charAt(0).toUpperCase() + t.slice(1); }
    readonly property bool presetTheme: container && st.theme !== "runes"

    // --- which theme ----------------------------------------------------------------------
    Seg {
        Layout.fillWidth: true
        options: (tb.st.themes || ["kde"]).map(t => [t, tb.label(t)])
        value: tb.st.theme
        enabledAll: !tb.st.unlocked
        onPicked: (v) => tb.run("gladsheim-colours use " + v)
    }
    PlasmaComponents.Label {
        visible: (tb.st.themes || []).length < 2
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: "Downloaded themes show up here. KDE original = KDE's own Breeze."
    }
    PlasmaComponents.Label {
        visible: tb.presetTheme && !tb.st.maker
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Kirigami.Theme.negativeTextColor
        font: Kirigami.Theme.smallFont
        text: "The colour-maker is missing – colours can't be applied."
    }

    // --- sliders ---------------------------------------------------------------------------
    GridLayout {
        visible: tb.has("glow") || tb.has("transparency")
        Layout.fillWidth: true
        columns: 2
        columnSpacing: Kirigami.Units.smallSpacing
        rowSpacing: 4
        Layout.topMargin: Kirigami.Units.smallSpacing * 2

        PlasmaComponents.Label { text: "Glow"; opacity: 0.75; font: Kirigami.Theme.smallFont; visible: tb.has("glow") }
        ColumnLayout {
            visible: tb.has("glow")
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Slider {
                id: glowSlider
                Layout.fillWidth: true
                from: -100; to: 100; stepSize: 5
                onPressedChanged: if (!pressed) tb.run("gladsheim-colours glow " + Math.round(value))
            }
            RowLayout {
                Layout.fillWidth: true
                opacity: 0.6
                PlasmaComponents.Label { text: "Shadow"; font: Kirigami.Theme.smallFont }
                Item { Layout.fillWidth: true }
                PlasmaComponents.Label { text: "Flat"; font: Kirigami.Theme.smallFont }
                Item { Layout.fillWidth: true }
                PlasmaComponents.Label { text: "Glow"; font: Kirigami.Theme.smallFont }
            }
        }
        PlasmaComponents.Label { text: "See-through"; opacity: 0.75; font: Kirigami.Theme.smallFont; visible: tb.has("transparency") }
        RowLayout {
            visible: tb.has("transparency")
            Layout.fillWidth: true
            PlasmaComponents.Slider {
                id: seeSlider
                Layout.fillWidth: true
                from: 0; to: 100; stepSize: 5
                onPressedChanged: if (!pressed) tb.run("gladsheim-colours transparency " + Math.round(value))
            }
            PlasmaComponents.Label { text: Math.round(seeSlider.value) + " %"; font: Kirigami.Theme.smallFont; Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8 }
        }
    }

    // --- Unlock / Lock ------------------------------------------------------------------------
    RowLayout {
        visible: tb.has("unlock") && !tb.st.unlocked
        Layout.fillWidth: true
        PlasmaComponents.Button {
            icon.name: "object-unlocked"
            text: "Unlock colours"
            font: Kirigami.Theme.smallFont
            onClicked: tb.run("gladsheim-colours unlock")
            PlasmaComponents.ToolTip.text: "Change surfaces, text, lines, accent or status colours one by one"
            PlasmaComponents.ToolTip.visible: hovered
        }
        Item { Layout.fillWidth: true }
        PlasmaComponents.Button {
            visible: !!tb.current && tb.current.own
            icon.name: "edit-delete"
            text: "Delete preset"
            font: Kirigami.Theme.smallFont
            onClicked: tb.run("gladsheim-colours delete " + tb.current.id)
        }
    }

    // Boot menu and login – separate from the colours (Markus 2026-12-16): changing presets
    // never asks for a password; this button does, once, and takes the current preset.
    ColumnLayout {
        visible: !!tb.st.bootLogin && !!tb.st.bootLogin.feature && !tb.st.unlocked
        Layout.fillWidth: true
        spacing: 2
        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.Label { text: "Boot and login"; font: Kirigami.Theme.smallFont; opacity: 0.75 }
            Item { Layout.fillWidth: true }
            PlasmaComponents.Button {
                enabled: !!tb.st.bootLogin && tb.st.bootLogin.possible
                icon.name: "system-lock-screen"
                text: "Use " + ((tb.st.bootLogin && tb.st.bootLogin.presetName) || "this preset")
                font: Kirigami.Theme.smallFont
                onClicked: tb.run("gladsheim-colours boot-login")
                PlasmaComponents.ToolTip.text: "The boot menu and login screen in this preset's colours – for every user. Asks for the admin password."
                PlasmaComponents.ToolTip.visible: hovered
            }
            PlasmaComponents.Button {
                text: "Image's own"
                font: Kirigami.Theme.smallFont
                onClicked: tb.run("gladsheim-colours boot-login reset")
                PlasmaComponents.ToolTip.text: "Back to the image's boot menu and login (asks for the admin password)"
                PlasmaComponents.ToolTip.visible: hovered
            }
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.65
            text: tb.st.bootLogin && tb.st.bootLogin.why ? tb.st.bootLogin.why
                  : "Boot menu at the next start, login at the next login. Changing presets doesn't change them."
        }
    }

    ColumnLayout {
        visible: tb.has("unlock") && tb.st.unlocked
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        // the five groups (Status = warning + error)
        Seg {
            Layout.fillWidth: true
            options: [["s", "Surfaces"], ["t", "Text"], ["l", "Lines"], ["a", "Accent"], ["st", "Status"]]
            value: tb.role === "w" || tb.role === "e" ? "st" : tb.role
            onPicked: (v) => tb.role = v === "st" ? "w" : v
        }
        Seg {
            visible: tb.role === "w" || tb.role === "e"
            Layout.fillWidth: true
            options: [["w", "Warning"], ["e", "Error"]]
            value: tb.role
            onPicked: (v) => tb.role = v
        }
        // the group's palette (+ = an own colour, kept in the palette)
        Flow {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Repeater {
                model: tb.pal[tb.role] || []
                delegate: PlasmaComponents.ToolButton {
                    id: chip
                    required property string modelData
                    implicitWidth: Kirigami.Units.gridUnit * 1.4
                    implicitHeight: implicitWidth
                    readonly property bool on: (tb.st.colours[tb.role] || "").toUpperCase() === modelData.toUpperCase()
                    onClicked: tb.run("gladsheim-colours pick " + tb.role + " '" + modelData + "'")
                    PlasmaComponents.ToolTip.text: modelData
                    PlasmaComponents.ToolTip.visible: hovered
                    contentItem: Rectangle {
                        radius: width / 2
                        color: chip.modelData
                        border.width: chip.on ? 3 : 1
                        border.color: chip.on ? Kirigami.Theme.highlightColor
                                              : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                    }
                }
            }
            PlasmaComponents.ToolButton {
                icon.name: "list-add"
                display: PlasmaComponents.AbstractButton.IconOnly
                text: "Add an own colour"
                onClicked: { picker.selectedColor = tb.st.colours[tb.role] || "#808080"; picker.open(); }
                PlasmaComponents.ToolTip.text: text
                PlasmaComponents.ToolTip.visible: hovered
            }
        }
        ColorDialog {
            id: picker
            title: "Own colour"
            onAccepted: {
                const c = selectedColor;
                const h = "#" + [c.r, c.g, c.b].map(v => ("0" + Math.round(v * 255).toString(16)).slice(-2)).join("");
                tb.run("gladsheim-colours palette-add " + tb.role + " '" + h + "' && gladsheim-colours pick "
                       + tb.role + " '" + h + "'");
            }
        }

        // Lock: save as a new preset? Yes (name) / No (discard) / Keep editing
        RowLayout {
            visible: tb.lockStep === ""
            Layout.fillWidth: true
            Item { Layout.fillWidth: true }
            PlasmaComponents.Button {
                icon.name: "object-locked"
                text: "Lock"
            font: Kirigami.Theme.smallFont
                onClicked: tb.lockStep = "ask"
            }
        }
        ColumnLayout {
            visible: tb.lockStep === "ask"
            Layout.fillWidth: true
            PlasmaComponents.Label { text: "Save as a new preset?"; font.weight: Font.DemiBold }
            RowLayout {
                PlasmaComponents.Button { text: "Yes"; icon.name: "document-save"; onClicked: { tb.lockStep = "name"; nameField.text = ""; nameField.forceActiveFocus(); } }
                PlasmaComponents.Button { text: "No"; icon.name: "edit-undo"; onClicked: tb.run("gladsheim-colours lock discard") }
                PlasmaComponents.Button { text: "Keep editing"; flat: true; onClicked: tb.lockStep = "" }
            }
        }
        RowLayout {
            visible: tb.lockStep === "name"
            Layout.fillWidth: true
            PlasmaComponents.TextField {
                id: nameField
                Layout.fillWidth: true
                placeholderText: "Name of the preset"
                maximumLength: 40
                onAccepted: saveBtn.clicked()
            }
            PlasmaComponents.Button {
                id: saveBtn
                text: "Save"
                icon.name: "document-save"
                enabled: nameField.text.trim().length > 0
                onClicked: tb.run("gladsheim-colours lock save " + panel.app.q(nameField.text.trim()))
            }
            PlasmaComponents.Button { text: "Back"; flat: true; onClicked: tb.lockStep = "ask" }
        }
    }
}
