// Get themes: the signed theme list from Markus-Peter/Avola-OS-Themes (gladsheim-themes list) with
// Download / Update / Remove, and – behind the test switch – installing an unsigned theme
// file. Contract: project doc claude/theme-downloads-handover.md.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Box {
    id: db
    property var panel
    title: "Get themes"
    icon: "get-hot-new-stuff"

    property var list: ({ themes: [], error: "", folder: "", test: false, signing: true })
    property string confirm: ""        // theme id asking "Remove?"
    property string pending: ""        // theme id waiting for the folder choice

    function refresh(force) {
        panel.app.exec.run("gladsheim-themes list" + (force ? " --refresh" : ""), (code, out) => {
            try { db.list = JSON.parse(out); } catch (e) {}
        });
    }
    function mb(b) { return b > 0 ? (b / 1e6 < 10 ? (b / 1e6).toFixed(1) : Math.round(b / 1e6)) + " MB" : ""; }
    function install(id) {
        if (!db.list.folder) { db.pending = id; folderPicker.open(); return; }
        panel.act("gladsheim-themes install " + panel.app.q(id));
    }
    Connections {
        target: panel.app
        function onExpandedChanged() { if (panel.app.expanded) db.refresh(false); }
    }
    Component.onCompleted: refresh(false)

    PlasmaComponents.Label {
        visible: !!db.list.error
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        font: Kirigami.Theme.smallFont
        opacity: 0.7
        text: db.list.error + (db.list.themes.length ? " – showing the last checked list." : "")
    }

    Repeater {
        model: db.list.themes
        delegate: RowLayout {
            id: row
            required property var modelData
            readonly property var t: modelData
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Rectangle {               // preview card (480×270 in the file)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 4.5
                Layout.preferredHeight: Kirigami.Units.gridUnit * 2.5
                radius: 4
                color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
                clip: true
                Image {
                    anchors.fill: parent
                    source: row.t.card ? "file://" + row.t.card : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.weight: Font.DemiBold
                    text: row.t.name + "  " + (row.t.installedVersion || row.t.version || "")
                          + (row.t.state === "update" ? " → " + row.t.version : "")
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font: Kirigami.Theme.smallFont
                    opacity: 0.75
                    text: row.t.unsigned ? "Unsigned test theme" : row.t.state === "needs-update"
                          ? "Needs a system update (" + row.t.why + ")"
                          : row.t.description + (row.t.bytes ? "  ·  " + db.mb(row.t.bytes) : "")
                    color: row.t.unsigned || row.t.state === "needs-update" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                }
            }
            // state buttons
            PlasmaComponents.Button {
                visible: row.t.state === "download" || row.t.state === "update"
                enabled: !panel.busy
                text: row.t.state === "update" ? "Update" : "Download"
                icon.name: "download"
                font: Kirigami.Theme.smallFont
                onClicked: db.install(row.t.id)
            }
            PlasmaComponents.Label {
                visible: row.t.state === "installed" && db.confirm !== row.t.id
                // a theme that comes with the image: always there, can't be removed
                text: row.t.system && !row.t.removable ? "Comes with Avola OS" : "Installed"
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            PlasmaComponents.ToolButton {
                visible: (row.t.state === "installed" || row.t.state === "update" || !!row.t.installedVersion)
                         && db.confirm !== row.t.id && row.t.removable !== false
                icon.name: "edit-delete"
                display: PlasmaComponents.AbstractButton.IconOnly
                text: "Remove " + row.t.name
                onClicked: db.confirm = row.t.id
                PlasmaComponents.ToolTip.text: text
                PlasmaComponents.ToolTip.visible: hovered
            }
            RowLayout {               // Remove? keep my presets / remove all / cancel
                visible: db.confirm === row.t.id
                spacing: 2
                PlasmaComponents.Button {
                    text: "Remove"; font: Kirigami.Theme.smallFont
                    onClicked: { db.confirm = ""; panel.act("gladsheim-themes remove " + panel.app.q(row.t.id)); }
                    PlasmaComponents.ToolTip.text: "Your own presets are kept"
                    PlasmaComponents.ToolTip.visible: hovered
                }
                PlasmaComponents.Button {
                    text: "Also my presets"; font: Kirigami.Theme.smallFont
                    onClicked: { db.confirm = ""; panel.act("gladsheim-themes remove " + panel.app.q(row.t.id) + " --drop-presets"); }
                }
                PlasmaComponents.ToolButton { icon.name: "dialog-cancel"; display: PlasmaComponents.AbstractButton.IconOnly; text: "Cancel"; onClicked: db.confirm = "" }
            }
        }
    }
    PlasmaComponents.Label {
        visible: !db.list.themes.length && !db.list.error
        text: "No themes online yet."
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    RowLayout {
        Layout.fillWidth: true
        PlasmaComponents.Label {
            Layout.fillWidth: true
            elide: Text.ElideMiddle
            font: Kirigami.Theme.smallFont
            opacity: 0.6
            text: db.list.folder ? "Folder: " + db.list.folder.replace(/^\/home\/[^\/]+/, "~") : "A folder is asked for at the first download."
        }
        PlasmaComponents.ToolButton {
            icon.name: "folder-open"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "Choose the themes folder"
            onClicked: { db.pending = ""; folderPicker.open(); }
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
        PlasmaComponents.ToolButton {
            icon.name: "view-refresh"
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "Check the theme list again"
            onClicked: db.refresh(true)
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
    }

    // test switch (off by default): unsigned theme files
    RowLayout {
        Layout.fillWidth: true
        PlasmaComponents.Switch {
            text: "Test themes"
            font: Kirigami.Theme.smallFont
            checked: db.list.test
            onToggled: panel.act("gladsheim-themes test " + (checked ? "on" : "off"))
            PlasmaComponents.ToolTip.text: "Install a theme file that isn't signed – for trying themes before they are published"
            PlasmaComponents.ToolTip.visible: hovered
        }
        Item { Layout.fillWidth: true }
        PlasmaComponents.Button {
            visible: db.list.test
            text: "Install a theme file…"
            icon.name: "document-open"
            font: Kirigami.Theme.smallFont
            onClicked: { if (!db.list.folder) { db.pending = "<file>"; folderPicker.open(); } else filePicker.open(); }
        }
    }

    Loader {
        id: folderPicker
        function open() { if (item) item.open(); else source = "FolderPicker.qml"; }
        onLoaded: {
            item.chosen.connect((path) => panel.act("gladsheim-themes folder " + panel.app.q(path)
                + (db.pending === "<file>" ? "" : db.pending ? " && gladsheim-themes install " + panel.app.q(db.pending) : "")));
            item.chosen.connect(() => { if (db.pending === "<file>") filePicker.open(); db.pending = ""; });
            item.open();
        }
    }
    Loader {
        id: filePicker
        function open() { if (item) item.open(); else source = "ThemeFilePicker.qml"; }
        onLoaded: {
            item.chosen.connect((path) => panel.act("gladsheim-themes install-file " + panel.app.q(path)));
            item.open();
        }
    }
}
