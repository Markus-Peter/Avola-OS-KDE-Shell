/*
 * Gladsheim Desktop wallpaper v0.1 – first scene: Runes, carved Yggdrasil.
 * The carving always glows and blends through the seven Gladsheim colours,
 * one colour per SecondsPerColour (default: one hour). The colour is worked out
 * from the clock, so every screen shows the same colour and a restart doesn't reset it.
 * Light on resources: two still pictures plus two glow layers whose opacity
 * changes a few times a minute – no shaders, so it also runs without 3D (VM).
 */
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

WallpaperItem {
    id: root

    readonly property var colours: ["gladsheim", "ember", "moss", "glacier", "bloodmoon", "copper", "aurora"]
    readonly property int period: Math.max(5, root.configuration.SecondsPerColour || 3600)
    readonly property int mode: root.configuration.Mode || 0
    readonly property bool dark: mode === 1 ? true
                               : mode === 2 ? false
                               : Kirigami.Theme.backgroundColor.hslLightness < 0.5

    // 2.4 = 40 % of the way from colour 2 to colour 3
    property real phase: 0
    function tick() { phase = (Date.now() / 1000 / period) % colours.length }

    Timer {
        // ~200 steps per colour, never faster than 25 fps, never slower than every 2 s
        interval: Math.max(40, Math.min(2000, root.period * 1000 / 200))
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: root.tick()
    }

    Rectangle { anchors.fill: parent; color: "black" }

    // The pictures are 2560×1440; this item has the same geometry as a
    // "crop to fill" of that picture, so the glow layers line up with the carving.
    Item {
        id: frame
        readonly property real s: Math.max(root.width / 2560, root.height / 1440)
        width: 2560 * s; height: 1440 * s
        anchors.centerIn: parent

        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../images/base-" + (root.dark ? "dark" : "light") + ".jpg")
            fillMode: Image.Stretch
            asynchronous: true; smooth: true; cache: false
        }

        Repeater {
            model: root.colours
            Image {
                required property int index
                required property string modelData
                readonly property int cur: Math.floor(root.phase) % root.colours.length
                readonly property int next: (cur + 1) % root.colours.length
                x: 854 * frame.s; y: 294 * frame.s
                width: 852 * frame.s; height: 852 * frame.s
                source: Qt.resolvedUrl("../images/glow-" + modelData + ".png")
                asynchronous: true; smooth: true
                z: index === next ? 2 : (index === cur ? 1 : 0)
                opacity: index === cur ? 1 : (index === next ? root.phase - Math.floor(root.phase) : 0)
                visible: opacity > 0.001
            }
        }
    }
}
