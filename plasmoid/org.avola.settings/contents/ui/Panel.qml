// The opened panel (Markus 2026-12-19; order of 2026-12-24): Desktop, Side panels, Look (theme gallery, colours, glow …),
// Background (with the watch), Caffeine, Animations – in one to three columns by width. The same panel is shown in the pop-up and,
// detached, in its own window (main.qml). Blocks reload their state when the panel
// opens (app.changed). Every control runs an Avola command, which only sets
// KDE's own settings.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: panel
    // Folded sections of this menu (Sub with `fold`; kept in the widget's config)
    property var folds: Plasmoid.configuration.foldedSections || []
    function isFolded(k) { return folds.indexOf(k) >= 0; }
    function toggleFold(k) {
        const f = folds.filter(x => x !== k);
        if (f.length === folds.length) f.push(k);
        Plasmoid.configuration.foldedSections = f;
    }
    property var app

    readonly property real gu: Kirigami.Units.gridUnit

    // Half the screen wide, as high as the content needs (scrolls if more)
    // Compact (Markus 2026-12-15): narrower, small type, labels beside their buttons
    // One column, Desktop on top (Markus 2026-12-24: "I actually like it that way"); wider, or as its own
    // window, the boxes stand in two or three columns. KDE keeps the size the user pulls it to.
    Layout.minimumWidth: gu * 30
    Layout.preferredWidth: gu * 32
    Layout.minimumHeight: gu * 20
    Layout.preferredHeight: Math.min(grid.implicitHeight + gu * 1.5, gu * 40)

    // --- state, refreshed from the commands ---------------------------------------
    property var levels: ({})          // part → level
    property var missing: ({})         // "part/level" → true when not installed
    property string textMode: "standard"
    property string windows: "off"
    property int strength: 30
    property string layoutName: "top"
    property string screens: "main"        // bar and dock on the main screen or on every screen (avola-layout screens)
    property bool ownDesktops: false       // KDE's "Switch desktops independently for each screen" (avola-workspaces)
    property string openApps: "all"        // open apps in the dock: on every workspace or only the current one's (KDE's setting)
    property string barMode: "always"
    property string dockMode: "covered"
    property int dockSize: 0           // pixels; 0 = default (moved here from the Center card)
    readonly property int dockDefault: Math.round(Kirigami.Units.gridUnit * (layoutName === "top" ? 1.8 : 2.6))
    property int barSize: 0            // pixels; 0 = default (1.8 grid units) – KDE's panel height
    readonly property int barDefault: Math.round(Kirigami.Units.gridUnit * 1.8)
    property string buttons: "right"
    // Pointer size and window border size – KDE's own settings, switched by avola-sizes (Markus 2026-12-23)
    readonly property var pointerSizes: [24, 32, 48, 64, 72, 96]
    readonly property var borderSizes: [["None", i18n("None")], ["Tiny", i18n("Tiny")], ["Normal", i18n("Normal")],
                                        ["Large", i18n("Large")], ["VeryLarge", i18n("Very large")],
                                        ["Huge", i18n("Huge")], ["VeryHuge", i18n("Very huge")]]
    property var sizes: ({ pointer: 24, pointerDefault: 32, border: "auto", borderDefault: "Large" })   // avola-sizes status
    // Desktop icons (avola-desktop-icons status, Markus 2026-12-25)
    property var icons: ({ on: false, home: false, trash: false, size: 64, side: "left", sort: "name" })
    readonly property var iconSizes: [22, 32, 48, 64, 96, 128, 256]
    property bool borderMoved: false       // the slider was moved since the status was read
    readonly property string borderNow: borderMoved ? borderSizes[borderSlider.v][0] : sizes.border
    function nearestIndex(list, x) {
        let best = 0;
        for (let i = 1; i < list.length; i++) if (Math.abs(list[i] - x) < Math.abs(list[best] - x)) best = i;
        return best;
    }
    function borderIndex(name) {
        for (let i = 0; i < borderSizes.length; i++) if (borderSizes[i][0] === name) return i;
        return 0;                          // "auto" – the theme's own (Breeze: no borders)
    }
    property string edge: "float"          // bars floating or on the screen edge (avola-dock edge)
    property string wallpaper: "theme"
    // avola-wallpaper info: theme wallpapers (index/count/name), own folder, slideshow
    property var wp: ({})
    property string bootLook: "std1"
    property string loginLook: "std1"
    property string bootBg: "granite"
    property bool sounds: true
    property bool folderIcons: false
    property var login: ({ available: false })     // avola-login status
    // Glow and glass (avola-glow)
    property int glowV: 0
    property int intensityV: 50
    property int seeV: 15
    // menus and pop-ups (avola-glow popups) + blur and window see-through (avola-glass), Markus 2026-12-22
    property var popups: null              // null = the theme's own
    property int popupsDefault: 15
    property int popupsMax: 80
    property var glass: ({ blur: 15, blurKde: true, blurDefault: 15, canBlur: true, active: 100, inactive: 100, min: 50 })
    property real glowMaxMm: 7.5
    readonly property bool isAvola: (themeBox.st.theme || "kde") === "kde"
    // In the bar (avola-applets): weather, terminals, meters, clock – on unless switched off
    property var applets: ({ weather: true, terminals: true, meters: true, clock: true })
    property string clockStyle: "stack"
    property string bars: "same"           // every screen's bar the same, or each its own (avola-layout bars)
    readonly property bool ownBars: panel.screens === "every" && panel.bars === "own"
    readonly property string onScreen: " --screen " + (app ? app.barScreen || 0 : 0)
    property bool busy: false
    property string message: ""

    readonly property var levelNames: [["std1", i18n("Breeze")], ["std2", i18n("Smooth")], ["runes", i18n("Runes")]]
    readonly property var partNames: [
        ["plasma-style", i18n("Panels")], ["icons", i18n("Icons")], ["decoration", i18n("Window borders")],
        ["kvantum", i18n("App controls")], ["cursors", i18n("Pointer")], ["sounds", i18n("Sounds")], ["splash", i18n("Splash")]]

    function refresh() {
        themeBox.refresh();
        watchBox.refresh();
        focusBlur.refresh();
        barColours.refresh();
        effectsBox.refresh();
        sidePanels.refresh();
        gallery.refresh(false);
        app.exec.run("avola-glow json", (c, out) => {
            try {
                const g = JSON.parse(out);
                panel.glowV = g.glow; panel.intensityV = g.intensity; panel.seeV = g.transparency;
                panel.glowMaxMm = g.maxMm || 7.5;
                glowSlider.value = g.glow; intensitySlider.value = g.intensity; seeSlider.value = g.transparency;
                panel.popups = (g.popups === undefined) ? null : g.popups;
                panel.popupsDefault = g.popupsDefault || 15; panel.popupsMax = g.popupsMax || 80;
                popupSlider.value = panel.popups === null ? panel.popupsDefault : panel.popups;
            } catch (e) {}
        });
        app.exec.run("avola-glass json", (c, out) => {
            try {
                panel.glass = JSON.parse(out);
                blurSlider.value = panel.glass.blur;
                activeSlider.value = panel.glass.active; inactiveSlider.value = panel.glass.inactive;
            } catch (e) {}
        });
        app.exec.run("avola-layout bars status", (c, out) => panel.bars = out.trim() === "own" ? "own" : "same");
        app.exec.run("avola-applets status" + panel.onScreen, (c, out) => {
            const a = {};
            out.split("\n").forEach(l => {
                const p = l.trim().split(/\s+/);
                if (p[0] === "clockstyle") panel.clockStyle = p[1] === "line" ? "line" : "stack";
                else if (p.length === 2) a[p[0]] = p[1] !== "off";
            });
            panel.applets = a;
        });
        panel.app.refreshPalettes();
        app.exec.run("avola-sounds status", (c, o) => panel.sounds = o.trim() !== "off");
        app.exec.run("avola-folder-icons status", (c, o) => panel.folderIcons = o.trim() === "on");
        app.exec.run("avola-login status", (c, o) => { try { panel.login = JSON.parse(o); } catch (e) {} });
        app.exec.run("avola-look status", (c, out) => {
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
        app.exec.run("avola-look parts", (c, out) => {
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
        app.exec.run("avola-layout status", (c, out) => {
            panel.layoutName = out.trim() === "bottom" ? "bottom" : "top";
        });
        app.exec.run("avola-layout screens status", (c, out) => panel.screens = out.trim() === "every" ? "every" : "main");
        app.exec.run("avola-layout openapps status", (c, out) => panel.openApps = out.trim() === "here" ? "here" : "all");
        app.exec.run("avola-workspaces status", (c, out) => panel.ownDesktops = out.trim() === "on");
        app.exec.run("avola-dock status", (c, out) => {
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
        app.exec.run("avola-dock buttons status", (c, out) => {
            const f = out.trim().split(/\s+/);
            if (f.length >= 2) { btnSizeSlider.value = parseInt(f[0]); btnStrengthSlider.value = parseInt(f[1]); }
            if (f.length >= 3) roundSlider.value = parseInt(f[2]);
        });
        app.exec.run("avola-dock edge status", (c, out) => panel.edge = out.trim() === "attach" ? "attach" : "float");
        app.exec.run("avola-buttons status", (c, out) => {
            panel.buttons = out.trim() === "left" ? "left" : "right";
        });
        app.exec.run("avola-sizes status", (c, out) => {
            try { panel.sizes = JSON.parse(out); } catch (e) { return; }
            panel.borderMoved = false;
            pointerSlider.value = panel.nearestIndex(panel.pointerSizes, panel.sizes.pointer);
            borderSlider.value = panel.borderIndex(panel.sizes.border);
        });
        app.exec.run("avola-desktop-icons status", (c, out) => {
            try { panel.icons = JSON.parse(out); } catch (e) { return; }
            iconSlider.value = panel.nearestIndex(panel.iconSizes, panel.icons.size);
        });
        app.exec.run("avola-wallpaper info", (c, out) => {
            try {
                panel.wp = JSON.parse(out);
                panel.wallpaper = panel.wp.source || "theme";
            } catch (e) {
                panel.wallpaper = "theme";
            }
        });
        app.exec.run("/usr/libexec/avola-system-look status", (c, out) => {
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

    // The pin (Pin.qml, Markus 2026-12-22) – in the title row; not in the detached window
    property bool detached: false
    Pin {
        id: pin
        visible: !panel.detached
        app: panel.app
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: Kirigami.Units.smallSpacing * 1.6
        // left of the scroll bar, not on it (Markus's screenshot, 2026-12-24)
        anchors.rightMargin: Kirigami.Units.smallSpacing * 2.5 + (scroll.QQC2.ScrollBar.vertical.size < 1 ? scroll.QQC2.ScrollBar.vertical.width : 0)
        z: 10
    }
    // Detach (Markus 2026-12-24): the whole menu as its own window; closing the window puts it back
    PlasmaComponents.ToolButton {
        visible: !panel.detached
        anchors.top: pin.top
        anchors.right: pin.left
        anchors.rightMargin: Kirigami.Units.smallSpacing
        width: pin.width; height: pin.height
        padding: 0
        z: 10
        onClicked: panel.app.detach()
        PlasmaComponents.ToolTip.text: i18n("Open as a window")
        PlasmaComponents.ToolTip.visible: hovered
        background: Rectangle {
            radius: width / 2
            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, parent.hovered ? 0.1 : 0)
            border.width: 1
            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
        }
        contentItem: Item {
            Glyph { anchors.centerIn: parent; width: pin.width * 0.58; height: width; name: "detach" }
        }
    }

    QQC2.ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        contentWidth: availableWidth
        // always visible while there is more to scroll (Markus 2026-12-23)
        QQC2.ScrollBar.vertical.policy: QQC2.ScrollBar.vertical.size < 1 ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff

        // The boxes in one, two or three columns, by width (Markus 2026-12-24) – each box says what is above it:
        //   1: Desktop, Side panels, Look, Background, Caffeine, Animations
        //   2: Desktop, Side panels | Look, Background, Caffeine, Animations
        //   3 (only in the window): Desktop, Caffeine, Animations | Look, Background | Side panels
        // An Item and not a GridLayout: there one tall box leaves a hole beside it.
        Item {
            id: grid
            width: parent.width
            readonly property real gap: Kirigami.Units.smallSpacing
            readonly property int columns: panel.detached && width > panel.gu * 66 ? 3 : width > panel.gu * 44 ? 2 : 1
            readonly property real cw: (width - (columns - 1) * gap) / columns
            function under(box) { return box.y + box.height + gap; }
            readonly property real colsEnd: Math.max(under(boxDesk), under(boxSide), under(boxLook), under(boxBack), under(boxAnim))
            readonly property real partsEnd: boxParts.visible ? under(boxParts) : colsEnd
            readonly property real bootEnd: boxBoot.visible ? under(boxBoot) : partsEnd
            implicitHeight: message.visible ? under(message) : bootEnd
            height: implicitHeight

            // ==== Look: the theme gallery and everything the theme changes =================
            Box {
                id: boxLook
                x: grid.columns > 1 ? grid.cw + grid.gap : 0; y: grid.columns > 1 ? 0 : grid.under(boxSide); width: grid.cw; height: implicitHeight
                title: i18n("Look")
                icon: "preferences-desktop-theme-global"

                ThemeGallery {
                    id: gallery
                    panel: panel
                    tb: themeBox
                }

                Sub { text: i18n("Colours"); fold: "colours-look"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("colours-look")
                // Theme colour and accent colour – two selectors (Markus 2026-12-19). Avola has one
                // theme colour (KDE's Breeze, greyed) and five accents (KDE's own accent colour
                // setting); a downloaded theme shows its own ranges: its surface presets (Black,
                // Dark grey …) and its accent presets.
                Field { label: i18n("Theme colour")
                    visible: panel.isAvola || themeBox.has("presets") || themeBox.has("palettes") || !!themeBox.st.lists
                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Swatch {
                            visible: panel.isAvola
                            enabled: false
                            opacity: 0.45
                            on: true
                            surface: true
                            fill: Kirigami.Theme.backgroundColor
                            ring: Kirigami.Theme.textColor
                            heart: Kirigami.Theme.highlightColor
                            tip: i18n("Avola has one theme colour – KDE's Breeze")
                        }
                        // colour lists (Supernova 2026.12.4+): the backgrounds – each brings its own
                        // accent (the heart); picking one sets that accent (Markus 2026-12-20)
                        Repeater {
                            model: themeBox.st.lists ? themeBox.st.lists.surfaces : []
                            Swatch {
                                required property var modelData
                                readonly property string m: themeBox.st.mode === "light" ? "light" : "dark"
                                readonly property var own: themeBox.st.lists.accents.find(a => a.id === modelData.accent)
                                surface: true
                                fill: (modelData[m] || {}).s || Kirigami.Theme.backgroundColor
                                ring: (modelData[m] || {}).l || "transparent"
                                heart: own ? own[m] : "transparent"
                                on: themeBox.st.lists.surface === modelData.id && !themeBox.st.lists.own
                                tip: own ? i18n("%1 – with %2", modelData.name, own.name) : modelData.name
                                enabled: !panel.busy && !themeBox.st.unlocked
                                onClicked: panel.act("avola-colours surface " + modelData.id)
                            }
                        }
                        Repeater {
                            model: panel.isAvola || themeBox.st.lists ? [] : panel.app.slugs.filter(s => !!panel.app.surfaces[s])
                            Swatch {
                                required property string modelData
                                readonly property var surf: panel.app.surfaces[modelData]
                                surface: true
                                fill: surf ? surf.s : Kirigami.Theme.backgroundColor
                                ring: surf ? surf.l : "transparent"
                                heart: surf ? surf.a : "transparent"
                                on: panel.app.slug === modelData
                                tip: panel.app.names[modelData] || modelData
                                onClicked: panel.app.choose(modelData, "")
                            }
                        }
                    }
                    PlasmaComponents.Label {
                        visible: panel.isAvola
                        text: i18n("Avola has one")
                        font: Kirigami.Theme.smallFont
                        opacity: 0.6
                    }
                }
                Field { label: i18n("Accent colour")
                    visible: panel.isAvola || themeBox.has("presets") || themeBox.has("palettes") || !!themeBox.st.lists
                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Repeater {        // Avola: Avola gold (default), Royal blue, Emerald, Crimson, Bright silver
                            model: panel.isAvola ? (themeBox.st.accents || []) : []
                            Swatch {
                                required property var modelData
                                // Avola gold has its own value in light mode
                                fill: panel.app.mode === "light" && modelData.light ? modelData.light : modelData.hex
                                on: themeBox.st.accent === modelData.id
                                tip: modelData.name
                                enabled: !panel.busy
                                onClicked: panel.act("avola-colours accent " + modelData.id)
                            }
                        }
                        Repeater {        // colour lists: any accent for the background in use
                            model: themeBox.st.lists ? themeBox.st.lists.accents : []
                            Swatch {
                                required property var modelData
                                fill: (themeBox.st.mode === "light" ? modelData.light : modelData.dark) || Kirigami.Theme.highlightColor
                                on: themeBox.st.lists.accent === modelData.id && !themeBox.st.lists.own
                                // the background's own accents are marked: its tonal one and (Midgard) its
                                // contrast one
                                readonly property var bg: themeBox.st.lists.surfaces.find(x => x.id === themeBox.st.lists.surface) || {}
                                mark: bg.tonal === modelData.id || bg.accent === modelData.id || bg.contrast === modelData.id
                                tip: bg.tonal === modelData.id ? i18n("%1 – this background's own", modelData.name)
                                     : bg.contrast === modelData.id ? i18n("%1 – this background's contrast accent", modelData.name)
                                     : modelData.name
                                enabled: !panel.busy && !themeBox.st.unlocked
                                onClicked: panel.act("avola-colours accent " + modelData.id)
                            }
                        }
                        Repeater {        // a downloaded theme: its accent presets
                            model: panel.isAvola || themeBox.st.lists ? [] : panel.app.slugs.filter(s => !panel.app.surfaces[s])
                            Swatch {
                                required property string modelData
                                fill: panel.app.accents[modelData] || Kirigami.Theme.highlightColor
                                on: panel.app.slug === modelData
                                tip: panel.app.names[modelData] || modelData
                                onClicked: panel.app.choose(modelData, "")
                            }
                        }
                    }
                }
                // Midgard 2026.12.4: "Contrast accents" – every background brings its contrast accent
                // instead of its tonal one (shown only when the theme lists the switch)
                Field { label: i18n("Contrast accents")
                    visible: !!themeBox.st.lists && (themeBox.st.lists.switches || []).some(x => x.id === "contrast")
                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: i18n("Each background with its earthy partner colour")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                            elide: Text.ElideRight
                        }
                        PlasmaComponents.Switch {
                            checked: !!themeBox.st.lists && !!themeBox.st.lists.contrastOn
                            enabled: !panel.busy && !themeBox.st.unlocked
                            onToggled: panel.act("avola-colours contrast " + (checked ? "on" : "off"))
                        }
                    }
                }
                Field { label: i18n("Mode")
                    visible: themeBox.has("mode")
                    Seg {
                        Layout.fillWidth: true
                        options: [["dark", i18n("Dark")], ["light", i18n("Light")]]
                        value: panel.app.mode
                        onPicked: (v) => panel.app.choose("", v)
                    }
                }
                PlasmaComponents.Label {
                    visible: panel.app.applying || panel.app.error !== ""
                    text: panel.app.applying ? i18n("Applying…") : panel.app.error
                    color: panel.app.error !== "" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                    font: Kirigami.Theme.smallFont
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }

                // the active theme's own controls (sliders, unlock / lock, login screen)
                ThemeBox {
                    id: themeBox
                    panel: panel
                }
                // Button strength belongs to the theme (claude/bar-look-handover.md); hidden for Avola
                Field { label: i18n("Button strength")
                    visible: themeBox.has("buttons")
                    Sleek {
                        id: btnStrengthSlider
                        Layout.fillWidth: true
                        from: 0; to: 100; step: 5
                        value: 12
                        onPressedChanged: if (!pressed) panel.act("avola-dock buttons opacity " + v)
                    }
                    PlasmaComponents.Label { text: btnStrengthSlider.v + " %"; font: Kirigami.Theme.smallFont }
                }

                }

                // Glow and glass (Markus 2026-12-19, version 2): for every theme – Avola draws it in
                // its own small Plasma style (avola-glow), a downloaded theme through its
                // colour-maker. Light bleeding: dense at the edge, fading out up to ≈ 7.5 mm.
                Sub { text: i18n("Glow and glass"); fold: "glow"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("glow")
                GlowStrip {
                    Layout.fillWidth: true
                    glow: glowSlider.v
                    intensity: intensitySlider.v
                    see: seeSlider.v
                    round: roundSlider.v / 100
                }
                Field { label: i18n("Glow / shadow")
                    Sleek {
                        id: glowSlider
                        Layout.fillWidth: true
                        from: -100; to: 100; step: 5
                        value: panel.glowV
                        onPressedChanged: if (!pressed) panel.act("avola-glow glow " + v)
                    }
                    PlasmaComponents.Label {
                        text: glowSlider.v === 0 ? i18n("Flat") : (glowSlider.v > 0 ? "+" : "") + glowSlider.v
                        font: Kirigami.Theme.smallFont
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8
                    }
                }
                RowLayout {          // Shadow · Flat · Glow under the slider
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    Layout.rightMargin: Kirigami.Units.gridUnit * 1.8 + Kirigami.Units.smallSpacing
                    Layout.topMargin: -Kirigami.Units.smallSpacing
                    opacity: 0.6
                    PlasmaComponents.Label { text: i18n("Shadow"); font: Kirigami.Theme.smallFont }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents.Label { text: i18n("Flat"); font: Kirigami.Theme.smallFont }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents.Label { text: i18n("Glow"); font: Kirigami.Theme.smallFont }
                }
                Field { label: i18n("Intensity")
                    Sleek {
                        id: intensitySlider
                        Layout.fillWidth: true
                        from: 0; to: 100; step: 5
                        value: panel.intensityV
                        enabled: glowSlider.v !== 0
                        onPressedChanged: if (!pressed) panel.act("avola-glow intensity " + v)
                    }
                    PlasmaComponents.Label {
                        text: (intensitySlider.v / 100 * panel.glowMaxMm).toFixed(1) + " mm"
                        font: Kirigami.Theme.smallFont
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8
                    }
                }
                // See-through (Markus 2026-12-22): bars and dock, and – new – menus and pop-ups (every
                // Plasma pop-up: this menu, Pulse, the calendar, the tray …); blur = KWin's own setting
                PlasmaComponents.Label {
                    text: i18n("SEE-THROUGH")
                    font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    font.letterSpacing: 1
                    opacity: 0.6
                    Layout.topMargin: Kirigami.Units.smallSpacing
                }
                Field { label: i18n("Bars and dock")
                    Sleek {
                        id: seeSlider
                        Layout.fillWidth: true
                        from: 0; to: 100; step: 5
                        value: panel.seeV
                        onPressedChanged: if (!pressed) panel.act("avola-glow transparency " + v)
                    }
                    PlasmaComponents.Label {
                        text: seeSlider.v + " %"
                        font: Kirigami.Theme.smallFont
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8
                    }
                    Item { implicitWidth: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing * 2 }
                }
                Field { label: i18n("Pop-ups")
                    Sleek {
                        id: popupSlider
                        Layout.fillWidth: true
                        from: 0; to: panel.popupsMax; step: 5
                        value: panel.popups === null ? panel.popupsDefault : panel.popups
                        onPressedChanged: if (!pressed) { panel.popups = v; panel.act("avola-glow popups " + v); }
                    }
                    PlasmaComponents.Label {
                        text: popupSlider.v + " %"
                        font: Kirigami.Theme.smallFont
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.popups !== null
                        onClicked: {
                            panel.popups = null;
                            popupSlider.value = panel.popupsDefault;
                            panel.act("avola-glow popups theme");
                        }
                        PlasmaComponents.ToolTip { text: i18n("The theme's own (%1 %)", panel.popupsDefault) }
                    }
                }
                PlasmaComponents.Label {
                    visible: panel.popupsMax < 80
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: i18n("This theme keeps its pop-ups at least 60 % solid.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                Field { label: i18n("Blur behind")
                    enabled: panel.glass.canBlur !== false
                    Sleek {
                        id: blurSlider
                        Layout.fillWidth: true
                        from: 1; to: 15; step: 1
                        value: panel.glass.blur
                        onPressedChanged: if (!pressed) { panel.glass = Object.assign({}, panel.glass, { blur: v, blurKde: false });
                                                          panel.act("avola-glass blur " + v); }
                    }
                    PlasmaComponents.Label {
                        text: blurSlider.v
                        font: Kirigami.Theme.smallFont
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: !panel.glass.blurKde
                        onClicked: {
                            panel.glass = Object.assign({}, panel.glass, { blur: panel.glass.blurDefault, blurKde: true });
                            blurSlider.value = panel.glass.blurDefault;
                            panel.act("avola-glass blur kde");
                        }
                        PlasmaComponents.ToolTip { text: i18n("KDE's default") }
                    }
                }
                PlasmaComponents.Label {
                    visible: panel.glass.canBlur === false
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: i18n("Blur needs 3D acceleration – this computer can't show it (e.g. a virtual machine).")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }

                }
                // What the active theme brings beyond Avola shows up by itself (Markus 2026-12-19):
                // e.g. Supernova's mouse pointer and sounds – the theme's, or KDE's own instead
                Sub {
                    fold: "from"; panel: panel
                    visible: (themeBox.st.extras || []).length > 0 || (!!themeBox.st.pointer && !themeBox.st.pointer.kde)
                    text: i18n("From %1", themeBox.st.theme === "kde" ? "Avola" : gallery.nice(themeBox.st.theme || ""))
                }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("from")
                Repeater {
                    model: themeBox.st.extras || []
                    Field {
                        required property var modelData
                        label: modelData.name
                        Seg {
                            Layout.fillWidth: true
                            options: [["theme", modelData.theme], ["kde", modelData.kde]]
                            value: modelData.use
                            onPicked: (v) => panel.act("avola-colours part " + modelData.part + " " + v)
                        }
                    }
                }
                // Pointers painted from the theme's template (Supernova 2026.12.4+): its shape and
                // its busy pointer – while the theme's pointer is in use
                Field { label: i18n("Pointer")
                    visible: !!themeBox.st.pointer && !themeBox.st.pointer.kde
                    Seg {
                        Layout.fillWidth: true
                        options: themeBox.st.pointer ? themeBox.st.pointer.shapes : []
                        value: themeBox.st.pointer ? themeBox.st.pointer.shape : ""
                        onPicked: (v) => panel.act("avola-colours pointer shape " + v)
                    }
                }
                Field { label: i18n("Busy pointer")
                    visible: !!themeBox.st.pointer && !themeBox.st.pointer.kde
                    Seg {
                        Layout.fillWidth: true
                        options: themeBox.st.pointer ? themeBox.st.pointer.busys : []
                        value: themeBox.st.pointer ? themeBox.st.pointer.busy : ""
                        onPicked: (v) => panel.act("avola-colours pointer busy " + v)
                    }
                }
                }
                Sub { text: i18n("Login screen"); fold: "login"; panel: panel; visible: !!panel.login.available }
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: !!panel.login.available && !panel.isFolded("login")
                // The Avola login with this look (Markus 2026-12-20): the login stays Avola's (layout,
                // logo) and takes the current wallpaper and colours – only on this button, with the
                // admin password each time (pkexec); theme changes never touch the login by themselves
                Field { label: i18n("Use")
                    visible: !!panel.login.available
                    PillButton {
                        Layout.fillWidth: true
                        text: i18n("Use this look")
                        icon.name: "system-lock-screen"
                        enabled: !panel.busy
                        onClicked: panel.act("avola-login apply")
                        PlasmaComponents.ToolTip.text: i18n("The login shows your current wallpaper and colours – asks for your password")
                        PlasmaComponents.ToolTip.visible: hovered
                    }
                    PillButton {
                        text: i18n("Avola's own")
                        enabled: !panel.busy
                        onClicked: panel.act("avola-login reset")
                        PlasmaComponents.ToolTip.text: i18n("The plain Avola login again – asks for your password")
                        PlasmaComponents.ToolTip.visible: hovered
                    }
                }

                }
                Sub { text: i18n("Sounds and folders"); fold: "sounds"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("sounds")
                // Sounds and folders
                PlasmaComponents.Switch {
                    font: Kirigami.Theme.smallFont
                    text: i18n("System sounds")
                    checked: panel.sounds
                    onToggled: panel.act("avola-sounds " + (checked ? "on" : "off"))
                    PlasmaComponents.ToolTip.text: i18n("KDE's own event sounds on or off – the sound theme stays")
                    PlasmaComponents.ToolTip.visible: hovered
                }
                PlasmaComponents.Switch {
                    font: Kirigami.Theme.smallFont
                    text: i18n("Folder icons show what's inside")
                    checked: panel.folderIcons
                    onToggled: panel.act("avola-folder-icons " + (checked ? "on" : "off"))
                    PlasmaComponents.ToolTip.text: i18n("Pictures, videos, music, documents – folders in your home folder only")
                    PlasmaComponents.ToolTip.visible: hovered
                }

                }
            }

            // ==== Desktop: bars, dock, sizes, what is in the bar, background ================
            Box {
                id: boxDesk
                x: 0; y: 0; width: grid.cw; height: implicitHeight
                title: i18n("Desktop")
                icon: "view-split-left-right"


                Sub { text: i18n("Bars and dock"); fold: "bars"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("bars")
                Field { label: i18n("Layout")
                Seg {
                    Layout.fillWidth: true
                    options: [["top", i18n("Top bar + dock")], ["bottom", i18n("Bottom panel")]]
                    value: panel.layoutName
                    // Run outside Plasma: the switch restarts the shell, which would end it
                    onPicked: (v) => panel.act('systemd-run --user --quiet --collect --unit=avola-layout-switch-$(date +%s) "$(command -v avola-layout)" ' + v)
                }
                }
                // One bar and dock, or one set per screen (Markus 2026-12-25). Run outside Plasma: switching back takes
                // the other screens' bars away, with this menu if it was opened there
                Field { label: i18n("Show on")
                Seg {
                    Layout.fillWidth: true
                    equal: true
                    options: [["main", i18n("Main screen")], ["every", i18n("Every screen")]]
                    value: panel.screens
                    enabledAll: !panel.busy
                    onPicked: (v) => {
                        panel.screens = v;
                        panel.act('systemd-run --user --quiet --collect --wait --unit=avola-layout-screens-$(date +%s) "$(command -v avola-layout)" screens ' + v);
                    }
                }
                }
                // Each screen's bar its own (Markus 2026-12-26): the laptop's bar with less in it than the big screen's
                Field { label: i18n("Bars")
                visible: panel.screens === "every"
                Seg {
                    Layout.fillWidth: true
                    equal: true
                    options: [["same", i18n("All the same")], ["own", i18n("Each its own")]]
                    value: panel.bars
                    enabledAll: !panel.busy
                    onPicked: (v) => {
                        if (v === panel.bars) return;
                        panel.bars = v;
                        panel.act('systemd-run --user --quiet --collect --wait --unit=avola-layout-bars-$(date +%s) "$(command -v avola-layout)" bars ' + v);
                    }
                }
                }
                PlasmaComponents.Label {
                    visible: panel.screens === "every"
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: panel.ownBars
                        ? i18n("Each bar and dock keeps its own pinned apps and widgets. Open Avola settings on the screen whose bar you want to change. Sizes stay the same everywhere.")
                        : i18n("Each dock shows the windows of its own screen. Pinned apps and settings follow the main screen at the next login.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                // KDE's own setting (Window Management → Virtual Desktops), only switched here (Markus 2026-12-25)
                Field { label: i18n("Workspaces")
                    PlasmaComponents.Switch {
                        checked: panel.ownDesktops
                        enabled: !panel.busy
                        onToggled: {
                            panel.ownDesktops = checked;
                            panel.act("avola-workspaces independent " + (checked ? "on" : "off"));
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: i18n("Switch desktops independently")
                            font: Kirigami.Theme.smallFont
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: !panel.ownDesktops ? i18n("Off: all screens change together.")
                                : app.tiling === "on" ? i18n("On: only the screen with the mouse changes. Tiling may not follow on the other screens.")
                                : i18n("On: only the screen with the mouse changes, the others stay.")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.6
                        }
                    }
                }
                // KDE's "Show only tasks from the current desktop" on every dock, only switched here (Markus 2026-12-26)
                Field { label: i18n("Open apps")
                Seg {
                    Layout.fillWidth: true
                    equal: true
                    options: [["all", i18n("All workspaces")], ["here", i18n("This workspace")]]
                    value: panel.openApps
                    enabledAll: !panel.busy
                    onPicked: (v) => {
                        panel.openApps = v;
                        panel.act("avola-layout openapps " + v);
                    }
                }
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: panel.openApps === "all"
                        ? i18n("The dock shows every open app. A click takes you to its window, on another workspace too.")
                        : i18n("The dock shows only the apps open on the workspace you are on.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                Field { label: i18n("Top bar")
                Seg {
                    Layout.fillWidth: true
                    options: [["always", i18n("Always")], ["covered", i18n("Hide if covered")], ["hidden", i18n("Hidden")]]
                    value: panel.barMode
                    onPicked: (v) => panel.act("avola-dock bar " + v)
                }
                }
                // The full-width bars always sit on the screen edge (Markus 2026-12-23: a floating top bar
                // went flat – and lost its halo – whenever a window touched it); only the dock floats
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: panel.layoutName === "top"
                          ? i18n("The top bar sits on the screen edge, with a small gap at both sides.")
                          : i18n("The bars sit on the screen edge, with a small gap at both sides.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                // Bar height = KDE's own panel height (Edit mode → height), just switched here
                Field { label: i18n("Bar height")
                    Sleek {
                        id: barSlider
                        Layout.fillWidth: true
                        from: 24; to: 64; step: 2
                        value: panel.barDefault
                        onPressedChanged: if (!pressed) {
                            panel.barSize = v;
                            panel.act("avola-dock barsize " + panel.barSize);
                        }
                    }
                    PlasmaComponents.Label { text: barSlider.v + " px"; font: Kirigami.Theme.smallFont }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.barSize > 0
                        onClicked: {
                            panel.barSize = 0;
                            barSlider.value = panel.barDefault;
                            panel.act("avola-dock barsize default");
                        }
                        PlasmaComponents.ToolTip { text: i18n("Default height") }
                    }
                }
                // Our widgets' own look: icon size in the bar
                Field { label: i18n("Button size")
                    Sleek {
                        id: btnSizeSlider
                        Layout.fillWidth: true
                        from: 50; to: 100; step: 5
                        value: 70
                        onPressedChanged: if (!pressed) panel.act("avola-dock buttons size " + v)
                    }
                    PlasmaComponents.Label { text: btnSizeSlider.v + " %"; font: Kirigami.Theme.smallFont }
                }
                // One roundness for the desktop (Markus 2026-12-19): every pill and button of our
                // widgets – clock, meters, Avola menu, terminal buttons – and the buttons of this
                // menu. 0 square … 100 round ends. (KDE's own task bar, dock and tray keep the
                // Plasma style's corners – that would need our own code, not asked for yet.)
                Field { label: i18n("Roundness")
                    Sleek {
                        id: roundSlider
                        Layout.fillWidth: true
                        from: 0; to: 100; step: 5
                        value: 100
                        onPressedChanged: if (!pressed) panel.act("avola-dock buttons radius " + v)
                    }
                    PlasmaComponents.Label { text: roundSlider.v + " %"; font: Kirigami.Theme.smallFont }
                }
                Field { label: panel.layoutName === "top" ? i18n("Dock") : i18n("Bottom panel")
                Seg {
                    Layout.fillWidth: true
                    options: [["always", i18n("Always")], ["covered", i18n("Hide if covered")], ["hidden", i18n("Hidden")]]
                    value: panel.dockMode
                    onPicked: (v) => panel.act("avola-dock behaviour " + v)
                }
                }
                // The dock floating or on the screen edge – KDE's own panel setting "Floating"
                // (avola-dock edge; Markus 2026-12-21, for the dock only since 2026-12-23)
                Field { label: i18n("Dock position")
                    visible: panel.layoutName === "top"
                Seg {
                    Layout.fillWidth: true
                    options: [["float", i18n("Floating")], ["attach", i18n("On the edge")]]
                    value: panel.edge
                    onPicked: (v) => panel.act("avola-dock edge " + v)
                }
                }
                Field { label: panel.layoutName === "top" ? i18n("Dock size") : i18n("Panel size")
                    Sleek {
                        id: dockSlider
                        Layout.fillWidth: true
                        from: 24; to: 72; step: 2
                        value: panel.dockDefault
                        onPressedChanged: if (!pressed) {
                            panel.dockSize = v;
                            panel.act("avola-dock size " + panel.dockSize);
                        }
                    }
                    PlasmaComponents.Label { text: dockSlider.v + " px"; font: Kirigami.Theme.smallFont }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.dockSize > 0
                        onClicked: {
                            panel.dockSize = 0;
                            dockSlider.value = panel.dockDefault;
                            panel.act("avola-dock size default");
                        }
                        PlasmaComponents.ToolTip { text: i18n("Default size (as high as the top bar)") }
                    }
                }
                }

                // In the bar (Markus 2026-12-19): KDE's weather, the terminal buttons, the meters –
                // avola-applets takes the widget out of the panel or puts it back at its place
                Sub { text: i18n("In the bar"); fold: "bar"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("bar")
                PlasmaComponents.Label {
                    visible: panel.ownBars
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: app && app.barScreen > 0 ? i18n("For this screen's bar") : i18n("For the main screen's bar")
                    font: Kirigami.Theme.smallFont
                    color: Kirigami.Theme.highlightColor
                }
                Repeater {
                    model: [["clock", i18n("Clock"), i18n("Time and date, with calendar and world clocks")],
                            ["weather", i18n("Weather"), i18n("KDE's weather – the place is set in its own settings")],
                            ["terminals", i18n("Terminals"), i18n("Claude CLI and terminal (Yakuake)")],
                            ["meters", i18n("Meters"), i18n("CPU · GPU · RAM · CPU ° · GPU ° · Network")]]
                    RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        PlasmaComponents.Switch {
                            text: modelData[1]
                            font: Kirigami.Theme.smallFont
                            checked: panel.applets[modelData[0]] !== false
                            enabled: !panel.busy
                            onToggled: panel.act("avola-applets " + modelData[0] + " " + (checked ? "on" : "off") + panel.onScreen)
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                            text: modelData[2]
                            font: Kirigami.Theme.smallFont
                            opacity: 0.6
                        }
                    }
                }

                Field { label: i18n("Clock")
                visible: panel.applets.clock !== false
                Seg {
                    Layout.fillWidth: true
                    equal: true
                    options: [["stack", i18n("Two lines")], ["line", i18n("One line")]]
                    value: panel.clockStyle
                    enabledAll: !panel.busy
                    onPicked: (v) => { panel.clockStyle = v; panel.act("avola-applets clockstyle " + v + panel.onScreen); }
                }
                }

                // Colours in the bar (Markus 2026-12-20): bar icons Text colour | Accent | Partner, dock
                // halo Accent | Partner – each partner with its own ◀ ▶ (avola-partner)
                BarColoursBox {
                    id: barColours
                    panel: panel
                }
                }

                // Desktop icons (Markus 2026-12-25) – KDE's own Folder View settings, switched by avola-desktop-icons
                Sub { text: i18n("Desktop icons"); fold: "icons"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("icons")
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing * 2
                        PlasmaComponents.Switch {
                            checked: panel.icons.on
                            enabled: !panel.busy
                            onToggled: {
                                panel.icons = Object.assign({}, panel.icons, { on: checked });
                                panel.act("avola-desktop-icons " + (checked ? "on" : "off"));
                            }
                        }
                        PlasmaComponents.Label {      // with a wink (Markus: "you want a clean desktop, leave it off, but you can clutter it as well")
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: panel.icons.on
                                ? i18n("Creative chaos: on. Visitors coming? Switch it off – that only hides the mess, nothing gets deleted.")
                                : i18n("Spotless! You like it clean? Leave it off. You miss the clutter? Switch it on.")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.8
                        }
                    }
                    // Three buttons of one width, two lines high, and the hint beside them (Markus 2026-12-25: "a small,
                    // neat menu", no text below)
                    Field { label: i18n("Show")
                        visible: panel.icons.on
                        Repeater {
                            model: [["home", i18n("Home folder")], ["trash", i18n("Trash")], ["open", i18n("Open folder")]]
                            PillButton {
                                id: ib
                                required property var modelData
                                readonly property bool opens: modelData[0] === "open"
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 4.2
                                Layout.maximumWidth: Kirigami.Units.gridUnit * 4.2
                                Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 1.9)
                                topPadding: 2; bottomPadding: 2
                                leftPadding: Math.round(Kirigami.Units.gridUnit * 0.3); rightPadding: leftPadding
                                text: modelData[1]
                                checked: !opens && !!panel.icons[modelData[0]]
                                enabled: opens || !panel.busy
                                onClicked: opens ? app.exec.run("avola-desktop-icons open")
                                         : panel.act("avola-desktop-icons " + modelData[0] + (panel.icons[modelData[0]] ? " off" : " on"))
                                contentItem: PlasmaComponents.Label {
                                    text: ib.text
                                    font: Kirigami.Theme.smallFont
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    lineHeight: 0.9
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            Layout.leftMargin: Kirigami.Units.smallSpacing
                            wrapMode: Text.WordWrap
                            text: i18n("Drag files onto the desktop. Apps: right click in the start menu.")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.6
                        }
                    }
                    Field { label: i18n("Icon size")
                        visible: panel.icons.on
                        Sleek {
                            id: iconSlider
                            Layout.fillWidth: true
                            from: 0; to: panel.iconSizes.length - 1; step: 1
                            onPressedChanged: if (!pressed) panel.act("avola-desktop-icons size " + panel.iconSizes[v])
                        }
                        PlasmaComponents.Label { text: panel.iconSizes[iconSlider.v] + " px"; font: Kirigami.Theme.smallFont
                                                 Layout.minimumWidth: Kirigami.Units.gridUnit * 2.2 }
                    }
                    Field { label: i18n("Start at")
                        visible: panel.icons.on
                        Seg {
                            Layout.fillWidth: true
                            equal: true
                            options: [["left", i18n("Left")], ["right", i18n("Right")]]
                            value: panel.icons.side
                            onPicked: (v) => panel.act("avola-desktop-icons side " + v)
                        }
                    }
                    Field { label: i18n("Arrange")
                        visible: panel.icons.on
                        Seg {
                            Layout.fillWidth: true
                            equal: true
                            options: [["hand", i18n("By hand")], ["name", i18n("By name")], ["type", i18n("By type")], ["date", i18n("By date")]]
                            value: panel.icons.sort
                            onPicked: (v) => panel.act("avola-desktop-icons sort " + v)
                        }
                    }
                }

                // Windows (Markus 2026-12-21): their buttons, theme colour and effects together
                Sub { text: i18n("Windows"); fold: "windows"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("windows")
                Field { label: i18n("Buttons")
                Seg {
                    Layout.fillWidth: true
                    options: [["left", i18n("Left")], ["right", i18n("Right")]]
                    value: panel.buttons
                    onPicked: (v) => panel.act("avola-buttons " + v)
                }
                }
                // Windows in the theme colour – KDE's own colour-scheme keys (accentActiveTitlebar,
                // TintFactor), written into a copy of the scheme by avola-look
                Field { label: i18n("Theme colour")
                    visible: themeBox.has("windows")
                    Seg {
                        Layout.fillWidth: true
                        options: [["off", i18n("Off")], ["titlebar", i18n("Title bar")], ["whole", i18n("Whole window")]]
                        value: panel.windows
                        onPicked: (v) => panel.act("avola-look windows " + v + " " + panel.strength)
                    }
                }
                Field { label: i18n("Strength")
                    visible: themeBox.has("windows") && panel.windows === "whole"
                    Sleek {
                        id: strengthSlider
                        Layout.fillWidth: true
                        from: 5; to: 100; step: 5
                        value: panel.strength
                        onPressedChanged: if (!pressed) panel.act("avola-look windows whole " + v)
                    }
                    PlasmaComponents.Label { text: strengthSlider.v + " %"; font: Kirigami.Theme.smallFont }
                }

                // See-through windows (Markus 2026-12-22): KWin's own window rules (avola-glass) –
                // KWin fades the whole window; video players and games stay solid
                Field { label: i18n("See-through")
                    PlasmaComponents.Label { text: i18n("Active"); font: Kirigami.Theme.smallFont; opacity: 0.7 }
                    Sleek {
                        id: activeSlider
                        Layout.fillWidth: true
                        from: panel.glass.min || 50; to: 100; step: 5
                        value: panel.glass.active
                        onPressedChanged: if (!pressed) panel.act("avola-glass windows " + v + " " + inactiveSlider.v)
                    }
                    PlasmaComponents.Label { text: activeSlider.v + " %"; font: Kirigami.Theme.smallFont
                                             Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8 }
                }
                Field { label: ""
                    PlasmaComponents.Label { text: i18n("Others"); font: Kirigami.Theme.smallFont; opacity: 0.7 }
                    Sleek {
                        id: inactiveSlider
                        Layout.fillWidth: true
                        from: panel.glass.min || 50; to: 100; step: 5
                        value: panel.glass.inactive
                        onPressedChanged: if (!pressed) panel.act("avola-glass windows " + activeSlider.v + " " + v)
                    }
                    PlasmaComponents.Label { text: inactiveSlider.v + " %"; font: Kirigami.Theme.smallFont
                                             Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8 }
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: i18n("100 % = KDE's normal. The whole window fades, text too; video players and games stay solid.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                }

                // Pointer size and window borders (Markus 2026-12-23: thin window edges are hard to
                // grab, pointers small on 4K) – KDE's own settings (Pointers, Window Decorations),
                // only switched here by avola-sizes
                Sub { text: i18n("Pointer and window borders"); fold: "sizes"; panel: panel }
                ColumnLayout {      // folds with its heading
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    visible: !panel.isFolded("sizes")
                Field { label: i18n("Pointer size")
                    Sleek {
                        id: pointerSlider
                        Layout.fillWidth: true
                        from: 0; to: panel.pointerSizes.length - 1; step: 1
                        value: panel.nearestIndex(panel.pointerSizes, panel.sizes.pointer)
                        onPressedChanged: if (!pressed) panel.act("avola-sizes pointer " + panel.pointerSizes[v])
                    }
                    PlasmaComponents.Label { text: panel.pointerSizes[pointerSlider.v] + " px"; font: Kirigami.Theme.smallFont
                                             Layout.minimumWidth: Kirigami.Units.gridUnit * 1.8 }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.pointerSizes[pointerSlider.v] !== panel.sizes.pointerDefault
                        onClicked: {
                            pointerSlider.value = panel.nearestIndex(panel.pointerSizes, panel.sizes.pointerDefault);
                            panel.sizes = Object.assign({}, panel.sizes, { pointer: panel.sizes.pointerDefault });
                            panel.act("avola-sizes pointer default");
                        }
                        PlasmaComponents.ToolTip { text: i18n("Avola's default (%1 px)", panel.sizes.pointerDefault) }
                    }
                }
                Field { label: i18n("Window borders")
                    Sleek {
                        id: borderSlider
                        Layout.fillWidth: true
                        from: 0; to: panel.borderSizes.length - 1; step: 1
                        value: panel.borderIndex(panel.sizes.border)
                        onPressedChanged: if (!pressed) {
                            panel.borderMoved = true;
                            panel.act("avola-sizes border " + panel.borderSizes[v][0]);
                        }
                    }
                    PlasmaComponents.Label { text: panel.borderNow === "auto" ? i18n("Theme's own") : panel.borderSizes[borderSlider.v][1]
                                             font: Kirigami.Theme.smallFont
                                             Layout.minimumWidth: Kirigami.Units.gridUnit * 3.2 }
                    PlasmaComponents.ToolButton {
                        icon.name: "edit-undo"
                        enabled: panel.borderNow !== panel.sizes.borderDefault
                        onClicked: {
                            borderSlider.value = panel.borderIndex(panel.sizes.borderDefault);
                            panel.sizes = Object.assign({}, panel.sizes, { border: panel.sizes.borderDefault });
                            panel.borderMoved = false;
                            panel.act("avola-sizes border default");
                        }
                        PlasmaComponents.ToolTip { text: panel.sizes.borderDefault === "auto" ? i18n("Back to the theme's own")
                                                         : i18n("Avola's default (%1)", panel.borderSizes[panel.borderIndex(panel.sizes.borderDefault)][1]) }
                    }
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                    wrapMode: Text.WordWrap
                    text: i18n("Wider borders are easier to grab. Meta + right mouse button resizes a window from anywhere inside it.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.6
                }
                }
            }

            // ==== Side panels (Markus 2026-12-21): four small KDE panels at the screen sides =======
            // Full width under Look and Desktop; the switch in the title works while it's folded.
            Box {
                id: boxSide
                x: grid.columns === 3 ? 2 * (grid.cw + grid.gap) : 0; y: grid.columns === 3 ? 0 : grid.under(boxDesk); width: grid.cw; height: implicitHeight
                title: i18n("Side panels")
                icon: "view-split-left-right"
                hasSwitch: true
                checked: !!sidePanels.st.on
                onToggled: (on) => panel.act("avola-sidepanels all " + (on ? "on" : "off"))
                fold: "sidepanels"
                panel: panel
                SidePanelsBox {
                    id: sidePanels
                    panel: panel
                }
            }


            // ==== Background, right under the themes (Markus 2026-12-24): picture, focus blur, the watch, moving ====
            Box {
                x: boxLook.x; y: grid.under(boxLook); width: grid.cw; height: implicitHeight
                id: boxBack
                title: i18n("Background")
                icon: "preferences-desktop-wallpaper"
                fold: "background"
                panel: panel
                // Background: three sources (claude/wallpaper-switcher-handover.md) – the theme's
                // wallpapers with ◀ ▶, Bing's picture of the day, an own folder (KDE's slideshow)
                Seg {
                    Layout.fillWidth: true
                    options: [["theme", i18n("Theme")], ["bing", i18n("Bing of the day")], ["own", i18n("Own folder")]]
                    value: panel.wallpaper
                    onPicked: (v) => {
                        if (v === "own" && !panel.wp.folder) folderPicker.open();
                        else panel.act("avola-wallpaper " + v);
                    }
                }
                // ◀ ▶ right under the source: the theme's wallpapers, or the folder's pictures
                RowLayout {
                    visible: panel.wallpaper === "theme" || panel.wallpaper === "own"
                    Layout.fillWidth: true
                    PlasmaComponents.ToolButton {
                        icon.name: "go-previous"
                        enabled: !panel.busy
                        onClicked: panel.act("avola-wallpaper prev")
                        PlasmaComponents.ToolTip { text: i18n("Previous wallpaper") }
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        font: Kirigami.Theme.smallFont
                        text: panel.wallpaper === "theme"
                              ? ((panel.wp.themeIndex ?? 0) + 1) + "/" + (panel.wp.themeCount || 1)
                                + (panel.wp.themeName ? " · " + panel.wp.themeName : "")
                              : (panel.wp.slideshow ? i18n("Slideshow")
                                 : (panel.wp.pictureIndex >= 0 ? (panel.wp.pictureIndex + 1) + "/" + panel.wp.pictureCount + " · " : "")
                                   + (panel.wp.pictureName || ""))
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "go-next"
                        enabled: !panel.busy
                        onClicked: panel.act("avola-wallpaper next")
                        PlasmaComponents.ToolTip { text: i18n("Next wallpaper") }
                    }
                }
                // Own folder: KDE's slideshow (folder, interval, order) – switched, not replaced
                Field { label: i18n("Folder")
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
                        PlasmaComponents.ToolTip { text: i18n("Choose a folder") }
                    }
                }
                Field { label: i18n("Slideshow")
                    visible: panel.wallpaper === "own"
                    PlasmaComponents.Switch {
                        checked: !!panel.wp.slideshow
                        onToggled: panel.act("avola-wallpaper slideshow " + (checked ? "on" : "off"))
                    }
                    Seg {
                        visible: !!panel.wp.slideshow
                        Layout.fillWidth: true
                        options: [["sorted", i18n("Sorted")], ["random", i18n("Random")]]
                        value: panel.wp.order || "sorted"
                        onPicked: (v) => panel.act("avola-wallpaper order " + v)
                    }
                }
                Field { label: i18n("Every")
                    visible: panel.wallpaper === "own" && !!panel.wp.slideshow
                    Sleek {
                        id: intervalSlider
                        Layout.fillWidth: true
                        from: 1; to: 120; step: 1
                        value: panel.wp.interval || 30
                        onPressedChanged: if (!pressed) panel.act("avola-wallpaper slideshow on " + v)
                    }
                    PlasmaComponents.Label { text: i18n("%1 min", intervalSlider.v); font: Kirigami.Theme.smallFont }
                }
                // Focus blur – radial or linear, on every background (FocusBlurBox.qml, Markus 2026-12-20)
                FocusBlurBox {
                    id: focusBlur
                    panel: panel
                }
                // The watch in the theme's accent wallpapers (design 3c); its own heading while no
                // theme brings watch wallpapers (then it sits under "From <theme>")
                WatchBox {
                    id: watchBox
                    panel: panel
                    visible: true
                    // always there; greyed with a note until the theme has watch wallpapers
                    dark: (themeBox.st.mode || "dark") !== "light"
                }
                PlasmaComponents.Label {
                    text: i18n("Bing and your own folder stay when you change the theme.")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Loader {
                    id: folderPicker
                    function open() { if (item) item.open(); else source = "WallpaperFolderPicker.qml"; }
                    onLoaded: item.chosen.connect((path) => panel.act("avola-wallpaper own " + panel.app.q(path)))
                    onStatusChanged: if (status === Loader.Ready) item.open()
                }
            }

            // ==== Caffeine, above the animations (Markus 2026-12-24) – the same three times as in the cup's right-click menu ====
            Box {
                id: boxCaff
                x: grid.columns === 3 ? 0 : boxLook.x; y: grid.columns === 3 ? grid.under(boxDesk) : grid.under(boxBack); width: grid.cw; height: implicitHeight
                title: i18n("Caffeine")
                icon: "preferences-desktop-screensaver"
                fold: "caffeine"
                panel: panel
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    Field { label: i18n("Keep on")
                        Seg {
                            Layout.fillWidth: true
                            options: [["off", i18nc("caffeine", "Off")]]
                                .concat(app.caffeineTimes.map((m, i) => ["" + i, app.timeText(m)]), [["on", i18nc("caffeine without an end", "No limit")]])
                            value: !app.caffeine ? "off" : app.caffeineUntil === 0 ? "on" : "" + app.caffeineTimes.indexOf(app.caffeineChoice)
                            onPicked: (v) => {
                                if (v === "off") { if (app.caffeine) app.toggleCaffeine(); }
                                else app.startCaffeine(v === "on" ? 0 : app.caffeineTimes[parseInt(v)]);
                            }
                        }
                    }
                    Repeater {
                        model: 3
                        Field {
                            id: timeRow
                            required property int index
                            label: i18n("Time %1", index + 1)
                            Sleek {
                                id: timeSlider
                                Layout.fillWidth: true
                                from: 15; to: 720; step: 15
                                value: app.caffeineTimes[timeRow.index]
                                onPressedChanged: if (!pressed) app.setCaffeineTime(timeRow.index, v)
                            }
                            PlasmaComponents.Label { text: app.timeText(timeSlider.v); font: Kirigami.Theme.smallFont
                                                     Layout.preferredWidth: Kirigami.Units.gridUnit * 3.6 }
                            PlasmaComponents.ToolButton {
                                readonly property int std: [120, 240, 480][timeRow.index]
                                icon.name: "edit-undo"
                                enabled: timeSlider.v !== std
                                onClicked: { timeSlider.value = std; app.setCaffeineTime(timeRow.index, std); }
                                PlasmaComponents.ToolTip { text: i18n("Avola's default (%1)", app.timeText(parent.std)) }
                            }
                        }
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.gridUnit * 4.2 + Kirigami.Units.smallSpacing
                        wrapMode: Text.WordWrap
                        text: app.caffeineEnds ? i18n("On until %1, then the screen may dim, lock and sleep again.", app.caffeineEnds)
                             : i18n("Keeps the screen on: no dimming, no lock, no sleep. A right click on the cup in the bar offers the same times.")
                        font: Kirigami.Theme.smallFont
                        opacity: 0.6
                    }
                }
            }

            // ==== Animations, last (Markus 2026-12-24): KDE's window effects + Burn My Windows (EffectsBox.qml) ====
            Box {
                x: boxCaff.x; y: grid.under(boxCaff); width: grid.cw; height: implicitHeight
                id: boxAnim
                title: i18n("Animations")
                icon: "preferences-desktop-effects"
                fold: "animations"
                panel: panel
                EffectsBox {
                    id: effectsBox
                    panel: panel
                }
            }

            // ---- Look: every part at once, then one by one -----------------------
            Box {
                id: boxParts
                x: 0; y: grid.colsEnd; width: grid.width; height: implicitHeight
                title: i18n("Theme parts")
                // Runes only: its parts at three levels (KDE original is all Breeze,
                // a downloaded theme brings its own parts)
                visible: themeBox.has("look")
                icon: "preferences-desktop-theme"

                Seg {
                    Layout.fillWidth: true
                    options: panel.levelNames
                    // all parts on the same level → that level is lit
                    value: {
                        const v = panel.partNames.map(p => panel.levels[p[0]]);
                        return v.every(x => x && x === v[0]) ? v[0] : "";
                    }
                    onPicked: (v) => panel.act("avola-look look " + v)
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
                            PillButton {
                                required property var modelData
                                readonly property string part: partRow.modelData[0]
                                Layout.fillWidth: true
                                text: modelData[1]
                                checked: panel.levels[part] === modelData[0]
                                enabled: !panel.missing[part + "/" + modelData[0]]
                                onClicked: panel.act("avola-look part " + part + " " + modelData[0])
                            }
                        }
                    }
                }
                PlasmaComponents.Label {
                    visible: themeBox.has("text")
                    text: i18n("Text colour")
                    opacity: 0.8
                    Layout.topMargin: Kirigami.Units.smallSpacing
                }
                Seg {
                    visible: themeBox.has("text")
                    Layout.fillWidth: true
                    options: [["standard", i18n("White / black")], ["theme", i18n("Theme colour")]]
                    value: panel.textMode
                    onPicked: (v) => panel.act("avola-look text " + v)
                }
            }

            // ---- System looks (admin password) ---------------------------------------------
            Box {
                id: boxBoot
                x: 0; y: grid.partsEnd; width: grid.width; height: implicitHeight
                title: i18n("Boot and login (for every user)")
                // the boot menu / login levels belong to a theme (Runes now; Supernova later)
                visible: themeBox.has("bootLogin")
                icon: "system-lock-screen"

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    PlasmaComponents.Label { text: i18n("Boot menu"); opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: bootSeg; Layout.fillWidth: true; options: panel.levelNames; value: panel.bootLook; onPicked: (v) => panel.bootLook = v }
                    PlasmaComponents.Label { text: i18n("Login screen"); opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: loginSeg; Layout.fillWidth: true; options: panel.levelNames; value: panel.loginLook; onPicked: (v) => panel.loginLook = v }
                    PlasmaComponents.Label { text: i18n("Background"); opacity: 0.8; font: Kirigami.Theme.smallFont }
                    Seg { id: bgSeg; Layout.fillWidth: true; options: [["granite", i18n("Granite")], ["stones", i18n("Standing stones")]]; value: panel.bootBg; onPicked: (v) => panel.bootBg = v }
                }
                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: i18n("Asks for the admin password. Boot menu at the next start, login at the next login. The boot splash stays as it is for now.")
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                        wrapMode: Text.Wrap
                    }
                    PillButton {
                        text: i18n("Apply")
                        icon.name: "dialog-password"
                        onClicked: panel.act("pkexec /usr/libexec/avola-system-look set boot-look=" + bootSeg.value
                                             + " login-look=" + loginSeg.value + " boot-background=" + bgSeg.value)
                    }
                }
            }

            // ---- What happened ------------------------------------------------------------
            RowLayout {
                id: message
                y: grid.bootEnd; width: grid.width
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
