// The opened panel: compact blocks in two columns (design canvas
// "Gladsheim Settings – full panel"). Blocks reload their state when the panel
// opens (app.changed). Every control runs a Gladsheim command, which only sets
// KDE's own settings.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: panel
    property var app

    readonly property real gu: Kirigami.Units.gridUnit

    // Half the screen wide, as high as the content needs (scrolls if more)
    // Compact (Markus 2026-12-15): narrower, small type, labels beside their buttons
    Layout.minimumWidth: gu * 30
    Layout.preferredWidth: gu * 36
    Layout.minimumHeight: gu * 16
    Layout.preferredHeight: Math.min(grid.implicitHeight + gu * 1.5, gu * 40)

    // --- state, refreshed from the commands ---------------------------------------
    property var levels: ({})          // part → level
    property var missing: ({})         // "part/level" → true when not installed
    property string textMode: "standard"
    property string windows: "off"
    property int strength: 30
    property string layoutName: "top"
    property string barMode: "always"
    property string dockMode: "covered"
    property int dockSize: 0           // pixels; 0 = default (moved here from the Center card)
    readonly property int dockDefault: Math.round(Kirigami.Units.gridUnit * (layoutName === "top" ? 1.8 : 2.6))
    property int barSize: 0            // pixels; 0 = default (1.8 grid units) – KDE's panel height
    readonly property int barDefault: Math.round(Kirigami.Units.gridUnit * 1.8)
    property string buttons: "right"
    property string wallpaper: "theme"
    // gladsheim-wallpaper info: theme wallpapers (index/count/name), own folder, slideshow
    property var wp: ({})
    property string bootLook: "std1"
    property string loginLook: "std1"
    property string bootBg: "granite"
    property bool sounds: true
    property bool folderIcons: false
    property bool busy: false
    property string message: ""

    readonly property var levelNames: [["std1", "Breeze"], ["std2", "Smooth"], ["runes", "Runes"]]
    readonly property var partNames: [
        ["plasma-style", "Panels"], ["icons", "Icons"], ["decoration", "Window borders"],
        ["kvantum", "App controls"], ["cursors", "Pointer"], ["sounds", "Sounds"], ["splash", "Splash"]]

    function refresh() {
        themeBox.refresh();
        downloadsBox.refresh(false);
        panel.app.refreshPalettes();
        app.exec.run("gladsheim-sounds status", (c, o) => panel.sounds = o.trim() !== "off");
        app.exec.run("gladsheim-folder-icons status", (c, o) => panel.folderIcons = o.trim() === "on");
        app.exec.run("gladsheim-look status", (c, out) => {
            const lv = {};
            out.split("\n").forEach(l => {
                const p = l.trim().split(/\s+/);
                if (p.length < 2) return;
                if (p[0] === "text") panel.textMode = p[1];
                else if (p[0] === "windows") {
                    panel.windows = p[1];
                    if (p[2] && /^\d+$/.test(p[2])) panel.strength = parseInt(p[2]);
                } else if (p[0] !== "palette") lv[p[0]] = p[1];
            });
            panel.levels = lv;
        });
        app.exec.run("gladsheim-look parts", (c, out) => {
            const miss = {};
            out.split("\n").forEach(l => {
                const m = l.trim().match(/^(\S+)\s+(.*)$/);
                if (!m) return;
                m[2].split(",").forEach(x => {
                    const t = x.trim();
                    if (t.indexOf("(missing)") >= 0) miss[m[1] + "/" + t.split(" ")[0]] = true;
                });
            });
            panel.missing = miss;
        });
        app.exec.run("gladsheim-layout status", (c, out) => {
            panel.layoutName = out.trim() === "bottom" ? "bottom" : "top";
        });
        app.exec.run("gladsheim-dock status", (c, out) => {
            const f = out.trim().split(/\s+/);
            if (f.length >= 2) {
                panel.dockSize = /^\d+$/.test(f[1]) ? parseInt(f[1]) : 0;
                dockSlider.value = panel.dockSize > 0 ? panel.dockSize : panel.dockDefault;
            }
            if (f.length >= 3) panel.dockMode = f[2];
            if (f.length >= 4) panel.barMode = f[3];
            if (f.length >= 5) {
                panel.barSize = /^\d+$/.test(f[4]) ? parseInt(f[4]) : 0;
                barSlider.value = panel.barSize > 0 ? panel.barSize : panel.barDefault;
            }
        });
        app.exec.run("gladsheim-dock buttons status", (c, out) => {
            const f = out.trim().split(/\s+/);
            if (f.length >= 2) { btnSizeSlider.value = parseInt(f[0]); btnStrengthSlider.value = parseInt(f[1]); }
            if (f.length >= 3) roundSlider.value = parseInt(f[2]);
        });
        app.exec.run("gladsheim-buttons status", (c, out) => {
            panel.buttons = out.trim() === "left" ? "left" : "right";
        });
        app.exec.run("gladsheim-wallpaper info", (c, out) => {
            try {
                panel.wp = JSON.parse(out);
                panel.wallpaper = panel.wp.source || "theme";
            } catch (e) {
                panel.wallpaper = "theme";
            }
        });
        app.exec.run("/usr/libexec/gladsheim-system-look status", (c, out) => {
            out.split("\n").forEach(l => {
                const m = l.trim().match(/^([a-z-]+)=(\S*)$/);
                if (!m || !m[2]) return;
                if (m[1] === "boot-look") panel.bootLook = m[2];
                if (m[1] === "login-look") panel.loginLook = m[2];
                if (m[1] === "boot-background") panel.bootBg = m[2];
            });
        });
    }
    Component.onCompleted: refresh()
    Connections {
        target: panel.app
        function onRefreshed() { panel.refresh(); }
    }

    // Run a command, show its last line, then reload everything
    function act(cmd) {
        panel.busy = true;
        panel.message = "";
        app.exec.run(cmd, (code, out, err) => {
            panel.busy = false;
            const lines = (code === 0 ? out : (err || out)).trim().split("\n");
            panel.message = (code === 0 ? "" : "⚠ ") + lines[lines.length - 1];
            panel.refresh();
        });
    }

    QQC2.ScrollView {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        contentWidth: availableWidth

        GridLayout {
            id: grid
            width: parent.width
            columns: width > panel.gu * 26 ? 2 : 1
            columnSpacing: Kirigami.Units.smallSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            // ---- Theme: KDE original / downloaded, sliders, unlock/lock ------------
            ThemeBox {
                id: themeBox
                panel: panel
                Layout.alignment: Qt.AlignTop
            }

            // ---- Get themes: the signed list, downloads, the test switch -------------
            DownloadsBox {
                id: downloadsBox
                panel: panel
                Layout.alignment: Qt.AlignTop
            }

            // ---- Sounds and folders ----------------------------------------------
            Box {
                title: "Sounds and folders"
                icon: "preferences-desktop-sound"
                Layout.alignment: Qt.AlignTop
                PlasmaComponents.Switch {
                    font: Kirigami.Theme.smallFont
                    text: "System sounds"
                    checked: panel.sounds
                    onToggled: panel.act("gladsheim-sounds " + (checked ? "on" : "off"))
                    PlasmaComponents.ToolTip.text: "KDE's own event sounds on or off – the sound theme stays"
                    PlasmaComponents.ToolTip.visible: hovered
                }
                PlasmaComponents.Switch {
                    font: Kirigami.Theme.smallFont
                    text: "Folder icons show what's inside"
                    checked: panel.folderIcons
                    onToggled: panel.act("gladsheim-folder-icons " + (checked ? "on" : "off"))
                    PlasmaComponents.ToolTip.text: "Pictures, videos, music, documents – folders in your home folder only"
                    PlasmaComponents.ToolTip.visible: hovered
                }
            }

            // ---- Theme colour ---------------------------------------------------
            Box {
                title: "Theme colour"
                icon: "color-management"
                Layout.alignment: Qt.AlignTop
                visible: themeBox.has("presets") || themeBox.has("palettes") || themeBox.has("mode")

                Flow {
                    visible: themeBox.has("presets") || themeBox.has("palettes")
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing
                    Repeater {
                        model: panel.app.slugs
                        PlasmaComponents.ToolButton {
                            id: swatch
                            required property string modelData
                            implicitWidth: Kirigami.Units.gridUnit * 1.5
                            implicitHeight: implicitWidth
                            checked: panel.app.slug === modelData
                            onClicked: panel.app.choose(modelData, "")
                            PlasmaComponents.ToolTip.text: panel.app.names[modelData] || modelData
                            PlasmaComponents.ToolTip.visible: hovered
                            // Accent swatch: a dot in the accent. Surface swatch (Black, Dark
                            // grey, Grey): the surface, a thin ring in the line colour so black
                            // shows on a dark panel, and a small accent heart.
                            readonly property var surf: panel.app.surfaces[modelData]
                            contentItem: Rectangle {
                                radius: width / 2
                                color: swatch.surf ? swatch.surf.s
                                     : (panel.app.accents[swatch.modelData] || Kirigami.Theme.highlightColor)
                                border.width: swatch.checked ? 2 : (swatch.surf ? 1 : 0)
                                border.color: swatch.checked ? Kirigami.Theme.textColor
                                            : (swatch.surf ? swatch.surf.l : "transparent")
                                Rectangle {
                                    visible: !!swatch.surf
                                    anchors.centerIn: parent
                                    width: parent.width * 0.34
                                    height: width
                                    radius: width / 2
                                    color: swatch.surf ? swatch.surf.a : "transparent"
                                }
                            }
                        }
                    }
                }
                Seg {
                    visible: themeBox.has("mode")
                    Layout.fillWidth: true
                    Layout.maximumWidth: panel.gu * 12
                    options: [["dark", "Dark"], ["light", "Light"]]
                    value: panel.app.mode
                    onPicked: (v) => panel.app.choose("", v)
                }
                PlasmaComponents.Label {
                    visible: panel.app.applying || panel.app.error !== ""
                    text: panel.app.applying ? "Applying…" : panel.app.error
                    color: panel.app.error !== "" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                    font: Kirigami.Theme.smallFont
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                // Button strength belongs to the theme (Markus 2026-12-17; per-preset defaults come from
                // the theme – claude/bar-look-handover.md). Shown for every theme until releases
                // list the "buttons" control. KDE original: hidden (Markus 2026-12-17).
                Field { label: "Button strength"
                    visible: themeBox.has("buttons")
                    PlasmaComponents.Slider {
                        id: btnStrengthSlider
                        Layout.fillWidth: true
                        from: 0; to: 100; stepSize: 5
                        value: 12
                        onPressedChanged: if (!pressed) panel.act("gladsheim-dock buttons opacity " + Math.round(value))
                    }
                    PlasmaComponents.Label { text: Math.round(btnStrengthSlider.value) + " %"; font: Kirigami.Theme.smallFont }
                }
            }

            // ---- Look: every part at once, then one by one -----------------------
            Box {
                title: "Look"
                // Runes only: its parts at three levels (KDE original is all Breeze,
                // a downloaded theme brings its own parts)
                visible: themeBox.has("look")
                icon: "preferences-desktop-theme"
                Layout.rowSpan: 2
                Layout.alignment: Qt.AlignTop

                Seg {
                    Layout.fillWidth: true
                    options: panel.levelNames
                    // all parts on the same level → that level is lit
                    value: {
                        const v = panel.partNames.map(p => panel.levels[p[0]]);
                        return v.every(x => x && x === v[0]) ? v[0] : "";
                    }
                    onPicked: (v) => panel.act("gladsheim-look look " + v)
                }
                Repeater {
                    model: panel.partNames
                    RowLayout {
                        id: partRow
                        required property var modelData
                        Layout.fillWidth: true
                        PlasmaComponents.Label {
                            text: partRow.modelData[1]
                            Layout.preferredWidth: Kirigami.Units.gridUnit * 4.2
                            font: Kirigami.Theme.smallFont
                            elide: Text.ElideRight
                            opacity: 0.8
                        }
                        Repeater {
                            model: panel.levelNames
                            PlasmaComponents.Button {
                                required property var modelData
                                readonly property string part: partRow.modelData[0]
                                Layout.fillWidth: true
                                text: modelData[1]
                                checked: panel.levels[part] === modelData[0]
                                enabled: !panel.missing[part + "/" + modelData[0]]
                                onClicked: panel.act("gladsheim-look part " + part + " " + modelData[0])
                            }
                        }
                    }
                }
                PlasmaComponents.Label {
                    visible: themeBox.has("text")
                    text: "Text colour"
                    opacity: 0.8
                    Layout.topMargin: Kirigami.Units.smallSpacing
                }
                Seg {
                    visible: themeBox.has("text")
                    Layout.fillWidth: true
                    options: [["standard", "White / black"], ["theme", "Theme colour"]]
                    value: panel.textMode
                    onPicked: (v) => panel.act("gladsheim-look text " + v)
                }
            }

            // ---- Windows in theme colour (KDE original, Runes) -----------------------
            Box {
                title: "Windows"
                icon: "preferences-system-windows"
                Layout.alignment: Qt.AlignTop
                visible: themeBox.has("windows")
                Field { label: "Theme colour"
                Seg {
                    Layout.fillWidth: true
                    options: [["off", "Off"], ["titlebar", "Title bar"], ["whole", "Whole window"]]
                    value: panel.windows
                    onPicked: (v) => panel.act("gladsheim-look windows " + v + " " + panel.strength)
                }
                }
                Field { label: "Strength"
                    visible: panel.windows === "whole"
                    PlasmaComponents.Slider {
                        id: strengthSlider
                        Layout.fillWidth: true
                        from: 5; to: 100; stepSize: 5
                        value: panel.strength
                        onPressedChanged: if (!pressed) panel.act("gladsheim-look windows whole " + Math.round(value))
                    }
                    PlasmaComponents.Label { text: Math.round(strengthSlider.value) + " %"; font: Kirigami.Theme.smallFont }
                }
            }

            // ---- Desktop layout -------------------------------------------------------
            Box {
                title: "Desktop layout"
                icon: "view-split-left-right"
                Layout.alignment: Qt.AlignTop

                Field { label: "Layout"
                Seg {
                    Layout.fillWidth: true
                    options: [["top", "Top bar + dock"], ["bottom", "Bottom panel"]]
                    value: panel.layoutName
                    // Run outside Plasma: the switch restarts the shell, which would end it
                    onPicked: (v) => panel.act('systemd-run --user --quiet --collect --unit=gladsheim-layout-switch-$(date +%s) "$(command -v gladsheim-layout)" ' + v)
                }
                }
                Field { label: "Top bar"
                Seg {
                    Layout.fillWidth: true
                    options: [["always", "Always"], ["covered", "Hide if covered"], ["hidden", "Hidden"]]
                    value: panel.barMode
                    onPicked: (v) => panel.act("gladsheim-dock bar " + v)
                }
                }
                // Bar height = KDE's own panel height (Edit mode → height), just switched here
                Field { label: "Bar height"
                    PlasmaComponents.Slider {
                        id: barSlider
                        Layout.fillWidth: true
                        from: 24; to: 64; stepSize: 2
                        value: panel.barDefault
                        onPressedChanged: if (!pressed) {
                            panel.barSize = Math.round(value);
                            panel.act("gladsheim-dock barsize " + panel.barSize);
                        }
                    }
                    PlasmaComponents.Label { text: Math.round(barSlider.value) + " px"; font: Kirigami.Theme.smallFont }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.barSize > 0
                        onClicked: {
                            panel.barSize = 0;
                            barSlider.value = panel.barDefault;
                            panel.act("gladsheim-dock barsize default");
                        }
                        PlasmaComponents.ToolTip { text: "Default height" }
                    }
                }
                // Our widgets' own look: icon size and the pill behind the bar buttons
                Field { label: "Button size"
                    PlasmaComponents.Slider {
                        id: btnSizeSlider
                        Layout.fillWidth: true
                        from: 50; to: 100; stepSize: 5
                        value: 70
                        onPressedChanged: if (!pressed) panel.act("gladsheim-dock buttons size " + Math.round(value))
                    }
                    PlasmaComponents.Label { text: Math.round(btnSizeSlider.value) + " %"; font: Kirigami.Theme.smallFont }
                }
                // One roundness for every pill: clock, meters, Avola menu, terminal buttons
                // (Markus 2026-12-19: "make it more consistent") – 0 square … 100 round ends
                Field { label: "Pill roundness"
                    PlasmaComponents.Slider {
                        id: roundSlider
                        Layout.fillWidth: true
                        from: 0; to: 100; stepSize: 5
                        value: 100
                        onPressedChanged: if (!pressed) panel.act("gladsheim-dock buttons radius " + Math.round(value))
                    }
                    PlasmaComponents.Label { text: Math.round(roundSlider.value) + " %"; font: Kirigami.Theme.smallFont }
                }
                Field { label: panel.layoutName === "top" ? "Dock + corners" : "Bottom panel"
                Seg {
                    Layout.fillWidth: true
                    options: [["always", "Always"], ["covered", "Hide if covered"], ["hidden", "Hidden"]]
                    value: panel.dockMode
                    onPicked: (v) => panel.act("gladsheim-dock behaviour " + v)
                }
                }
                Field { label: "Size"
                    PlasmaComponents.Slider {
                        id: dockSlider
                        Layout.fillWidth: true
                        from: 24; to: 72; stepSize: 2
                        value: panel.dockDefault
                        onPressedChanged: if (!pressed) {
                            panel.dockSize = Math.round(value);
                            panel.act("gladsheim-dock size " + panel.dockSize);
                        }
                    }
                    PlasmaComponents.Label { text: Math.round(dockSlider.value) + " px"; font: Kirigami.Theme.smallFont }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.dockSize > 0
                        onClicked: {
                            panel.dockSize = 0;
                            dockSlider.value = panel.dockDefault;
                            panel.act("gladsheim-dock size default");
                        }
                        PlasmaComponents.ToolTip { text: "Default size (as high as the top bar)" }
                    }
                }
                Field { label: "Window buttons"
                Seg {
                    Layout.fillWidth: true
                    options: [["left", "Left"], ["right", "Right"]]
                    value: panel.buttons
                    onPicked: (v) => panel.act("gladsheim-buttons " + v)
                }
                }
            }

            // ---- Background ----------------------------------------------------------
            // Three sources (claude/wallpaper-switcher-handover.md): the theme's wallpapers with
            // ◀ ▶, Bing's picture of the day, an own folder (KDE's slideshow on/off, ◀ ▶ too).
            Box {
                title: "Background"
                icon: "preferences-desktop-wallpaper"
                Layout.alignment: Qt.AlignTop

                Seg {
                    Layout.fillWidth: true
                    options: [["theme", "Theme"], ["bing", "Bing of the day"], ["own", "Own folder"]]
                    value: panel.wallpaper
                    onPicked: (v) => {
                        if (v === "own" && !panel.wp.folder) folderPicker.open();
                        else panel.act("gladsheim-wallpaper " + v);
                    }
                }
                // ◀ ▶ right under the source: the theme's wallpapers, or the folder's pictures
                RowLayout {
                    visible: panel.wallpaper === "theme" || panel.wallpaper === "own"
                    Layout.fillWidth: true
                    PlasmaComponents.ToolButton {
                        icon.name: "go-previous"
                        enabled: !panel.busy
                        onClicked: panel.act("gladsheim-wallpaper prev")
                        PlasmaComponents.ToolTip { text: "Previous wallpaper" }
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        font: Kirigami.Theme.smallFont
                        text: panel.wallpaper === "theme"
                              ? ((panel.wp.themeIndex ?? 0) + 1) + "/" + (panel.wp.themeCount || 1)
                                + (panel.wp.themeName ? " · " + panel.wp.themeName : "")
                              : (panel.wp.slideshow ? "Slideshow"
                                 : (panel.wp.pictureIndex >= 0 ? (panel.wp.pictureIndex + 1) + "/" + panel.wp.pictureCount + " · " : "")
                                   + (panel.wp.pictureName || ""))
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "go-next"
                        enabled: !panel.busy
                        onClicked: panel.act("gladsheim-wallpaper next")
                        PlasmaComponents.ToolTip { text: "Next wallpaper" }
                    }
                }
                // Own folder: KDE's slideshow (folder, interval, order) – switched, not replaced
                Field { label: "Folder"
                    visible: panel.wallpaper === "own"
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: (panel.wp.folder || "").replace(/^\/(var\/)?home\/[^/]+/, "~")
                        elide: Text.ElideMiddle
                        font: Kirigami.Theme.smallFont
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "document-open-folder"
                        onClicked: folderPicker.open()
                        PlasmaComponents.ToolTip { text: "Choose a folder" }
                    }
                }
                Field { label: "Slideshow"
                    visible: panel.wallpaper === "own"
                    PlasmaComponents.Switch {
                        checked: !!panel.wp.slideshow
                        onToggled: panel.act("gladsheim-wallpaper slideshow " + (checked ? "on" : "off"))
                    }
                    Seg {
                        visible: !!panel.wp.slideshow
                        Layout.fillWidth: true
                        options: [["sorted", "Sorted"], ["random", "Random"]]
                        value: panel.wp.order || "sorted"
                        onPicked: (v) => panel.act("gladsheim-wallpaper order " + v)
                    }
                }
                Field { label: "Every"
                    visible: panel.wallpaper === "own" && !!panel.wp.slideshow
                    PlasmaComponents.Slider {
                        id: intervalSlider
                        Layout.fillWidth: true
                        from: 1; to: 120; stepSize: 1
                        value: panel.wp.interval || 30
                        onPressedChanged: if (!pressed) panel.act("gladsheim-wallpaper slideshow on " + Math.round(value))
                    }
                    PlasmaComponents.Label { text: Math.round(intervalSlider.value) + " min"; font: Kirigami.Theme.smallFont }
                }
                PlasmaComponents.Label {
                    text: "Bing and your own folder stay when you change the theme."
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Loader {
                    id: folderPicker
                    function open() { if (item) item.open(); else source = "WallpaperFolderPicker.qml"; }
                    onLoaded: item.chosen.connect((path) => panel.act("gladsheim-wallpaper own " + panel.app.q(path)))
                    onStatusChanged: if (status === Loader.Ready) item.open()
                }
            }

            // ---- System looks (admin password) ---------------------------------------------
            Box {
                title: "Boot and login (for every user)"
                // the boot menu / login levels belong to a theme (Runes now; Supernova later)
                visible: themeBox.has("bootLogin")
                icon: "system-lock-screen"
                Layout.columnSpan: grid.columns
                Layout.alignment: Qt.AlignTop

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    PlasmaComponents.Label { text: "Boot menu"; opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: bootSeg; Layout.fillWidth: true; options: panel.levelNames; value: panel.bootLook; onPicked: (v) => panel.bootLook = v }
                    PlasmaComponents.Label { text: "Login screen"; opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: loginSeg; Layout.fillWidth: true; options: panel.levelNames; value: panel.loginLook; onPicked: (v) => panel.loginLook = v }
                    PlasmaComponents.Label { text: "Background"; opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: bgSeg; Layout.fillWidth: true; options: [["granite", "Granite"], ["stones", "Standing stones"]]; value: panel.bootBg; onPicked: (v) => panel.bootBg = v }
                }
                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: "Asks for the admin password. Boot menu at the next start, login at the next login. The boot splash stays as it is for now."
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                        wrapMode: Text.Wrap
                    }
                    PlasmaComponents.Button {
                        text: "Apply"
                        icon.name: "dialog-password"
                        onClicked: panel.act("pkexec /usr/libexec/gladsheim-system-look set boot-look=" + bootSeg.value
                                             + " login-look=" + loginSeg.value + " boot-background=" + bgSeg.value)
                    }
                }
            }

            // ---- What happened ------------------------------------------------------------
            RowLayout {
                Layout.columnSpan: grid.columns
                Layout.fillWidth: true
                visible: panel.busy || panel.message !== ""
                PlasmaComponents.BusyIndicator {
                    running: panel.busy
                    visible: running
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: panel.message
                    wrapMode: Text.Wrap
                    color: panel.message.startsWith("⚠") ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                }
            }
        }
    }
}
