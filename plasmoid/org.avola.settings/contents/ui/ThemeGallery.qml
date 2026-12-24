// Theme gallery (Markus 2026-12-19, version 1): choosing and downloading are one place. Cards
// you scroll sideways – Avola (KDE's own Breeze, built in: no download, no delete) first, then
// every theme of the signed list (avola-themes list) and every theme already on the computer.
// A card shows what can be done: In use ✓ · Use · Download · Update · delete (with "keep my
// presets?"). Below: the themes folder, check again, and the test switch for unsigned files.
// Commands: avola-colours use <id>, avola-themes install|remove|folder|test|install-file.
// Contract: project doc claude/theme-downloads-handover.md.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: g
    property var panel
    property var tb                     // ThemeBox: st (active theme, installed themes)
    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    property var list: ({ themes: [], error: "", folder: "", test: false, signing: true })
    property string confirm: ""         // theme id asking "Remove?"
    property string pending: ""         // theme id waiting for the folder choice
    readonly property real cardW: Kirigami.Units.gridUnit * 7.2

    function refresh(force) {
        panel.app.exec.run("avola-themes list" + (force ? " --refresh" : ""), (code, out) => {
            try { g.list = JSON.parse(out); } catch (e) {}
        });
    }
    function mb(b) { return b > 0 ? (b / 1e6 < 10 ? (b / 1e6).toFixed(1) : Math.round(b / 1e6)) + " MB" : ""; }
    function install(id) {
        if (!g.list.folder) { g.pending = id; folderPicker.open(); return; }
        panel.act("avola-themes install " + panel.app.q(id));
    }
    function nice(id) { return id.charAt(0).toUpperCase() + id.slice(1); }

    // Avola first, then the online list, then themes only on this computer
    readonly property var cards: {
        const st = g.tb ? g.tb.st : { theme: "kde", themes: ["kde"] };
        const out = [{ id: "kde", name: "Avola", description: i18n("KDE's Breeze, clean and fast. Built in."),
                       builtin: true, state: "installed" }];
        const seen = { kde: true };
        (g.list.themes || []).forEach(t => { seen[t.id] = true; out.push(t); });
        (st.themes || []).forEach(id => {
            if (seen[id]) return;
            seen[id] = true;
            out.push({ id: id, name: g.nice(id), description: i18n("On this computer"), state: "installed", local: true });
        });
        return out;
    }
    readonly property string active: g.tb ? (g.tb.st.theme || "kde") : "kde"
    readonly property bool locked: g.tb ? !!g.tb.st.unlocked : false   // own colour mix open

    Connections {
        target: panel.app
        function onExpandedChanged() { if (panel.app.expanded) g.refresh(false); }
    }
    Component.onCompleted: refresh(false)

    PlasmaComponents.Label {
        visible: !!g.list.error
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        font: Kirigami.Theme.smallFont
        opacity: 0.7
        text: (g.list.themes || []).length ? i18n("%1 – showing the last checked list.", g.list.error) : g.list.error
    }

    // --- the cards ------------------------------------------------------------------------
    Item {
        Layout.fillWidth: true
        implicitHeight: view.implicitHeight

        ListView {
            id: view
            anchors.left: parent.left
            anchors.right: parent.right
            implicitHeight: contentItem.childrenRect.height + (contentWidth > width ? bar.implicitHeight + Kirigami.Units.smallSpacing : 0)
            QQC2.ScrollBar.horizontal: QQC2.ScrollBar { id: bar; policy: size < 1 ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff }
            orientation: ListView.Horizontal
            spacing: Kirigami.Units.smallSpacing
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: g.cards
            Behavior on contentX { enabled: !view.moving; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property var t: modelData
                readonly property bool isActive: g.active === t.id
                readonly property bool installed: !!t.builtin || !!t.local || t.state === "installed"
                                                  || t.state === "update" || !!t.installedVersion
                width: g.cardW
                height: col.implicitHeight + Kirigami.Units.smallSpacing * 2
                radius: Kirigami.Units.cornerRadius
                color: isActive ? Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.14)
                                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.05)
                border.width: 1
                border.color: isActive ? Kirigami.Theme.highlightColor
                            : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)

                ColumnLayout {
                    id: col
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Kirigami.Units.smallSpacing
                    spacing: 2

                    // picture: the theme's card (480×270), or a small drawing for Avola
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: width * 9 / 16
                        radius: 4
                        clip: true
                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
                        Image {
                            anchors.fill: parent
                            visible: !!card.t.card
                            source: card.t.card ? "file://" + card.t.card : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        // Avola = KDE's Breeze: a bar and a window with a title bar in the accent
                        Item {
                            anchors.fill: parent
                            visible: !!card.t.builtin
                            Rectangle { x: parent.width * 0.08; y: parent.height * 0.09; width: parent.width * 0.84; height: parent.height * 0.1; radius: 2; color: Kirigami.Theme.backgroundColor; opacity: 0.9 }
                            Rectangle { x: parent.width * 0.22; y: parent.height * 0.32; width: parent.width * 0.56; height: parent.height * 0.5; radius: 3; color: Kirigami.Theme.backgroundColor
                                Rectangle { width: parent.width; height: Math.max(3, parent.height * 0.14); radius: 3; color: Kirigami.Theme.highlightColor } }
                        }
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            visible: !card.t.card && !card.t.builtin
                            width: Kirigami.Units.iconSizes.medium; height: width
                            source: "preferences-desktop-theme-global"
                            opacity: 0.5
                        }
                        Rectangle {        // ✓ on the theme in use
                            visible: card.isActive
                            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 4
                            width: Kirigami.Units.iconSizes.small * 1.2; height: width; radius: width / 2
                            color: Kirigami.Theme.highlightColor
                            Kirigami.Icon { anchors.centerIn: parent; width: parent.width * 0.7; height: width; source: "checkmark"; color: Kirigami.Theme.highlightedTextColor; isMask: true }
                        }
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        font.weight: Font.DemiBold
                        text: card.t.name + (card.t.state === "update" ? "  → " + card.t.version : "")
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        Layout.preferredHeight: fm.height * 2
                        Layout.maximumHeight: fm.height * 2
                        verticalAlignment: Text.AlignTop
                        wrapMode: Text.Wrap
                        clip: true
                        font: Kirigami.Theme.smallFont
                        opacity: card.t.unsigned || card.t.state === "needs-update" ? 1 : 0.7
                        color: card.t.unsigned || card.t.state === "needs-update" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                        text: card.t.unsigned ? i18n("Unsigned test theme")
                              : card.t.state === "needs-update" ? i18n("Needs a system update (%1)", card.t.why)
                              : (card.t.description || "") + (card.t.bytes && !card.installed ? " · " + g.mb(card.t.bytes) : "")
                        FontMetrics { id: fm; font: Kirigami.Theme.smallFont }
                    }

                    // actions
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        visible: g.confirm !== card.t.id
                        spacing: 3
                        PlasmaComponents.Label {      // Avola: always there
                            visible: !!card.t.builtin && !card.isActive
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            font: Kirigami.Theme.smallFont
                            opacity: 0.6
                            text: i18n("built in")
                        }
                        PlasmaComponents.Label {
                            visible: card.isActive
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            font: Kirigami.Theme.smallFont
                            color: Kirigami.Theme.highlightColor
                            text: i18n("In use")
                        }
                        // Avola in use: back to its default look (scheme, Avola gold, soft glow) –
                        // the same as "Use" (Markus 2026-12-19); the wallpaper stays
                        PillButton {
                            tight: true
                            visible: !!card.t.builtin && card.isActive
                            enabled: !g.locked && !panel.busy
                            text: i18n("Reset")
                            font: Kirigami.Theme.smallFont
                            onClicked: panel.act("avola-colours use kde")
                            PlasmaComponents.ToolTip.text: i18n("Back to Avola's look: its colours, Avola gold, soft glow. The wallpaper stays.")
                            PlasmaComponents.ToolTip.visible: hovered
                        }
                        PillButton {
                            tight: true
                            visible: !card.isActive && card.installed
                            Layout.fillWidth: true
                            accent: true
                            enabled: !g.locked && !panel.busy && card.t.state !== "needs-update"
                            text: i18n("Use")
                            font: Kirigami.Theme.smallFont
                            onClicked: panel.act("avola-colours use " + panel.app.q(card.t.id))
                        }
                        PillButton {
                            tight: true
                            visible: card.t.state === "download" || card.t.state === "update"
                            Layout.fillWidth: true
                            enabled: !panel.busy
                            text: card.t.state === "update" ? i18n("Update") : i18n("Download")
                            icon.name: card.t.state === "update" ? "" : "download"      // beside "Use" there is no room for it
                            font: Kirigami.Theme.smallFont
                            onClicked: g.install(card.t.id)
                        }
                        PillButton {
                            tight: true
                            visible: !card.t.builtin && !!card.installed && card.t.removable !== false
                            icon.name: "edit-delete"
                            display: PlasmaComponents.AbstractButton.IconOnly
                            text: i18n("Remove %1", card.t.name)
                            Layout.preferredWidth: implicitHeight
                            onClicked: g.confirm = card.t.id
                            PlasmaComponents.ToolTip.text: text
                            PlasmaComponents.ToolTip.visible: hovered
                        }
                        PlasmaComponents.Label {
                            visible: !card.t.builtin && !!card.t.system && card.t.removable === false && !card.isActive
                            font: Kirigami.Theme.smallFont
                            opacity: 0.6
                            text: i18n("comes with Avola OS")
                        }
                    }
                    // Remove? keep my presets / remove all / cancel
                    ColumnLayout {
                        visible: g.confirm === card.t.id
                        Layout.fillWidth: true
                        spacing: 2
                        PillButton {
                            tight: true
                            Layout.fillWidth: true
                            text: i18n("Remove"); font: Kirigami.Theme.smallFont
                            onClicked: { g.confirm = ""; panel.act("avola-themes remove " + panel.app.q(card.t.id)); }
                            PlasmaComponents.ToolTip.text: i18n("Your own presets are kept")
                            PlasmaComponents.ToolTip.visible: hovered
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            PillButton {
                                tight: true
                                Layout.fillWidth: true
                                text: i18n("Also my presets"); font: Kirigami.Theme.smallFont
                                onClicked: { g.confirm = ""; panel.act("avola-themes remove " + panel.app.q(card.t.id) + " --drop-presets"); }
                            }
                            PillButton { tight: true; icon.name: "dialog-cancel"; display: PlasmaComponents.AbstractButton.IconOnly; text: i18n("Cancel"); onClicked: g.confirm = "" }
                        }
                    }
                }
            }
        }
        // ◀ ▶ over the edges while there is more to scroll to
        PlasmaComponents.ToolButton {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: !view.atXBeginning
            icon.name: "go-previous"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: i18n("Previous themes")
            onClicked: view.contentX = Math.max(0, view.contentX - view.width * 0.8)
        }
        PlasmaComponents.ToolButton {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: !view.atXEnd
            icon.name: "go-next"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: i18n("More themes")
            onClicked: view.contentX = Math.min(view.contentWidth - view.width, view.contentX + view.width * 0.8)
        }
    }
    // --- folder, check again, test themes --------------------------------------------------
    RowLayout {
        Layout.fillWidth: true
        spacing: 2
        PlasmaComponents.Switch {
            text: i18n("Test themes")
            font: Kirigami.Theme.smallFont
            checked: g.list.test
            onToggled: panel.act("avola-themes test " + (checked ? "on" : "off"))
            PlasmaComponents.ToolTip.text: i18n("Install a theme file that isn't signed – for trying themes before they are published")
            PlasmaComponents.ToolTip.visible: hovered
        }
        PillButton {
            visible: g.list.test
            text: i18n("Install a theme file…")
            icon.name: "document-open"
            font: Kirigami.Theme.smallFont
            onClicked: { if (!g.list.folder) { g.pending = "<file>"; folderPicker.open(); } else filePicker.open(); }
        }
        Item { Layout.fillWidth: true }
        PlasmaComponents.ToolButton {
            icon.name: "folder-open"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: g.list.folder ? i18n("Themes folder: %1 – choose another", g.list.folder.replace(/^\/(var\/)?home\/[^\/]+/, "~"))
                                : i18n("Choose the themes folder (asked for at the first download)")
            onClicked: { g.pending = ""; folderPicker.open(); }
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
        PlasmaComponents.ToolButton {
            icon.name: "view-refresh"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: i18n("Check the theme list again")
            onClicked: g.refresh(true)
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
    }

    Loader {
        id: folderPicker
        function open() { if (item) item.open(); else source = "FolderPicker.qml"; }
        onLoaded: {
            item.chosen.connect((path) => panel.act("avola-themes folder " + panel.app.q(path)
                + (g.pending === "<file>" ? "" : g.pending ? " && avola-themes install " + panel.app.q(g.pending) : "")));
            item.chosen.connect(() => { if (g.pending === "<file>") filePicker.open(); g.pending = ""; });
            item.open();
        }
    }
    Loader {
        id: filePicker
        function open() { if (item) item.open(); else source = "ThemeFilePicker.qml"; }
        onLoaded: {
            item.chosen.connect((path) => panel.act("avola-themes install-file " + panel.app.q(path)));
            item.open();
        }
    }
}
