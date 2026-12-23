// The watch in a theme's accent wallpapers – a theme extra under "From <theme>" (Supernova 2026.12.4+),
// design 3c (Markus 2026-12-20; claude/supernova-accent-wallpapers-watch-handover.md §4):
// Watch switch at the right edge; Hands as a full-width choice; below, left: Hour stars and Seconds
// (switch right after the label) and the theme's wallpapers as preview chips; right: a big round
// live preview of the chosen wallpaper's watch area. Off = everything below greyed out.
// Everything runs `avola-wallpaper watch …`; the settings are kept per theme.
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: wb
    property var panel
    property bool dark: true
    property var info: ({ available: false, wallpapers: [] })      // avola-wallpaper watch status
    property string previewId: ""                                    // the chip shown in the preview
    readonly property var walls: info.wallpapers || []
    readonly property var shown: walls.find(w => w.id === previewId)
                                 || walls.find(w => w.current) || (walls.length ? walls[0] : null)
    // Always shown (Markus 2026-12-20: "not even one setting for the watch"): without accent
    // wallpapers with a watch (Supernova 2026.12.4+) only the Watch row, greyed, with a note
    readonly property bool ready: !!info.available
    Layout.fillWidth: true
    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    function refresh() {
        panel.app.exec.run("avola-wallpaper watch status", (code, out) => {
            try { wb.info = JSON.parse(out); } catch (e) { wb.info = { available: false, wallpapers: [] }; }
        });
    }
    function set(args) { panel.act("avola-wallpaper watch " + args); }

    // Watch: label + "A watch in the wallpaper", switch at the right edge
    Field { label: i18n("Watch")
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: wb.ready ? i18n("A watch in the wallpaper")
                : i18n("Comes with the accent wallpapers of Supernova 2026.12.4 and later themes")
            font: Kirigami.Theme.smallFont
            opacity: wb.ready ? 1 : 0.6
            wrapMode: Text.WordWrap
        }
        PlasmaComponents.Switch {
            enabled: wb.ready
            checked: wb.ready && !!wb.info.watch
            onToggled: wb.set(checked ? "on" : "off")
        }
    }
    // Living wallpapers (motion-1, Midgard 2026.12.4): Moving on/off, Speed and Strength (0…100,
    // default 50) – `avola-wallpaper watch motion|speed|strength`, kept per theme like the watch
    Field { label: i18n("Moving")
        visible: wb.ready && !!wb.info.living
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: wb.info.calm ? i18n("Still – animations are off (the calm button in the Avola menu)")
                               : i18n("Living wallpapers – mist, water, stars, rain and snow move")
            font: Kirigami.Theme.smallFont
            wrapMode: Text.WordWrap
        }
        PlasmaComponents.Switch {
            enabled: !wb.info.calm
            checked: wb.info.motion !== false
            onToggled: wb.set("motion " + (checked ? "on" : "off"))
        }
    }
    Field { label: i18n("Speed")
        visible: wb.ready && !!wb.info.living
        enabled: wb.info.motion !== false && !wb.info.calm
        opacity: enabled ? 1 : 0.45
        Sleek {
            id: speedSlider
            Layout.fillWidth: true
            from: 0; to: 100; step: 5
            value: Math.round((wb.info.speed !== undefined ? wb.info.speed : 0.5) * 100)
            onPressedChanged: if (!pressed) wb.set("speed " + v)
        }
        PlasmaComponents.Label { text: speedSlider.v + " %"; font: Kirigami.Theme.smallFont }
    }
    Field { label: i18n("Strength")
        visible: wb.ready && !!wb.info.living
        enabled: wb.info.motion !== false && !wb.info.calm
        opacity: enabled ? 1 : 0.45
        Sleek {
            id: strengthSlider
            Layout.fillWidth: true
            from: 0; to: 100; step: 5
            value: Math.round((wb.info.strength !== undefined ? wb.info.strength : 0.5) * 100)
            onPressedChanged: if (!pressed) wb.set("strength " + v)
        }
        PlasmaComponents.Label { text: strengthSlider.v + " %"; font: Kirigami.Theme.smallFont }
    }
    Field { label: i18n("Hands")
        visible: wb.ready
        enabled: !!wb.info.watch
        opacity: enabled ? 1 : 0.45
        Seg {
            Layout.fillWidth: true
            options: [["hands", i18n("Hands")], ["comets", i18n("Comets")], ["orbits", i18n("Orbits")], ["stars", i18n("Hour stars")]]
            value: wb.info.style || "hands"
            onPicked: (v) => wb.set("style " + v)
        }
    }
    RowLayout {
        visible: wb.ready
        Layout.fillWidth: true
        enabled: !!wb.info.watch
        opacity: enabled ? 1 : 0.45
        spacing: Kirigami.Units.smallSpacing

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
            RowLayout {
                PlasmaComponents.Label { text: i18n("Hour stars"); font: Kirigami.Theme.smallFont; opacity: 0.75 }
                PlasmaComponents.Switch {
                    checked: !!(wb.shown && wb.shown.stars)
                    onToggled: if (wb.shown) wb.set("stars " + (checked ? "on " : "off ") + wb.shown.id)
                    PlasmaComponents.ToolTip.text: wb.shown ? i18n("For %1", wb.shown.name) : i18n("For this wallpaper")
                    PlasmaComponents.ToolTip.visible: hovered
                }
            }
            RowLayout {
                PlasmaComponents.Label { text: i18n("Seconds"); font: Kirigami.Theme.smallFont; opacity: 0.75 }
                PlasmaComponents.Switch {
                    checked: !!wb.info.seconds
                    onToggled: wb.set("seconds " + (checked ? "on" : "off"))
                }
            }
            PlasmaComponents.Label {
                text: i18n("Preview on")
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                Layout.topMargin: Kirigami.Units.smallSpacing
            }
            Flow {
                Layout.fillWidth: true
                spacing: 3
                Repeater {
                    model: wb.walls
                    PillButton {
                        required property var modelData
                        text: modelData.name
                        font: Kirigami.Theme.smallFont
                        accent: wb.shown && wb.shown.id === modelData.id
                        onClicked: wb.previewId = modelData.id
                    }
                }
            }
        }

        // the big round live preview: the wallpaper's watch area, coloured with KDE's accent
        Item {
            id: pv
            readonly property real d: Math.min(Kirigami.Units.gridUnit * 11, wb.width * 0.5)
            Layout.preferredWidth: d
            Layout.preferredHeight: d
            Layout.alignment: Qt.AlignTop

            // the smallest picture that has a watch place
            // Midgard: night and day put the watch in different spots (atByMode)
            readonly property var atMap: wb.shown ? ((wb.shown.atByMode || {})[wb.dark ? "dark" : "light"] || wb.shown.at || {}) : ({})
            readonly property string size: {
                if (!wb.shown) return "";
                const keys = Object.keys(pv.atMap);
                keys.sort((a, b) => parseInt(a) - parseInt(b));
                return keys.length ? keys[0] : "";
            }
            readonly property var at: wb.shown && pv.size ? pv.atMap[pv.size] : [0, 0, 1]
            // show about 1.25 R around the centre
            readonly property real s: pv.d / (2.5 * pv.at[2])
            readonly property string root: wb.shown ? "file://" + wb.shown.path + "/contents" : ""

            Item {
                id: area
                anchors.fill: parent
                // round: the circle masks the layer (the watch canvas must stay visible to paint)
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: circle
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
                Item {
                    width: parseInt(pv.size) * pv.s
                    height: parseInt(pv.size.split("x")[1] || "0") * pv.s
                    x: pv.d / 2 - pv.at[0] * pv.s
                    y: pv.d / 2 - pv.at[1] * pv.s
                    Image {
                        id: pvBase
                        anchors.fill: parent
                        visible: false
                        asynchronous: true
                        sourceSize.width: Math.round(parent.width)
                        source: pv.size ? pv.root + (wb.dark ? "/images_dark/" : "/images/") + pv.size + ".jpg" : ""
                    }
                    Image {
                        id: pvLayer
                        anchors.fill: parent
                        visible: false
                        asynchronous: true
                        sourceSize.width: Math.round(parent.width)
                        source: pv.size ? pv.root + "/accent/" + (wb.dark ? "dark" : "light") + "/" + pv.size + ".jpg" : ""
                    }
                    ShaderEffect {
                        anchors.fill: parent
                        property variant baseImage: pvBase
                        property variant accentLayer: pvLayer
                        property color accent: Kirigami.Theme.highlightColor
                        fragmentShader: Qt.resolvedUrl("../shaders/accent.frag.qsb")
                    }
                }
                WatchFace {
                    anchors.centerIn: parent
                    visible: !!wb.info.watch
                    active: wb.visible && !!wb.info.watch
                    radius: pv.at[2] * pv.s
                    k: Math.min(parseInt(pv.size) || 1, parseInt(pv.size.split("x")[1] || "1")) / 1080 * pv.s
                    style: wb.info.style || "hands"
                    stars: !!(wb.shown && wb.shown.stars)
                    seconds: !!wb.info.seconds
                    accent: Kirigami.Theme.highlightColor
                    dark: wb.dark
                }
            }
            Rectangle {
                id: circle
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            Rectangle {                          // a thin rim
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.2)
            }
        }
    }
}
