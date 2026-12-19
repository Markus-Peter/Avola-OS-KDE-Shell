// The live strip above the glow sliders (Markus 2026-12-19, version 2): a small bar on a dark
// desktop with the light bleeding (or the shadow) as the sliders stand – drawn here as rings of
// falling strength, the same falloff avola-glow writes into the panel background.
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: strip
    property real glow: 0             // -100 … 100
    property real intensity: 50       // 0 … 100 (≈ 0 … 7.5 mm)
    property real see: 15             // 0 … 100
    property real round: 1            // 0 … 1 (Roundness)
    implicitHeight: Kirigami.Units.gridUnit * 3.2
    radius: Kirigami.Units.cornerRadius
    clip: true
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#0b1320" }
        GradientStop { position: 0.65; color: "#1b3a58" }
        GradientStop { position: 1; color: "#0a111b" }
    }
    // light bleeding: share of the way out → strength (as in avola-glow)
    readonly property var falloff: [[0, 1], [0.06, 0.78], [0.16, 0.52], [0.3, 0.30], [0.5, 0.14], [0.72, 0.05], [1, 0]]
    function at(t) {
        for (let i = 1; i < falloff.length; i++)
            if (t <= falloff[i][0]) {
                const a = falloff[i - 1], b = falloff[i];
                return a[1] + (b[1] - a[1]) * (t - a[0]) / (b[0] - a[0]);
            }
        return 0;
    }
    readonly property real reach: Math.max(1, Kirigami.Units.gridUnit * 0.9 * intensity / 100)
    readonly property real peak: glow > 0 ? 0.35 + 0.65 * glow / 100 : 0.15 + 0.55 * -glow / 100
    readonly property color tint: glow >= 0 ? Kirigami.Theme.highlightColor : "black"
    readonly property int rings: 24

    Repeater {
        model: strip.glow === 0 ? 0 : strip.rings
        Rectangle {
            required property int index
            readonly property real step: strip.reach / strip.rings
            readonly property real d: (index + 1) * step
            anchors.centerIn: bar
            width: bar.width + 2 * d
            height: bar.height + 2 * d
            radius: bar.radius + d
            color: "transparent"
            border.width: step + 0.6
            border.color: Qt.rgba(strip.tint.r, strip.tint.g, strip.tint.b, strip.peak * strip.at((index + 0.5) / strip.rings))
        }
    }
    Rectangle {
        id: bar
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.gridUnit * 3
        height: Kirigami.Units.gridUnit * 1.4
        radius: height / 2 * strip.round
        color: Qt.rgba(0.137, 0.149, 0.161, Math.max(0.12, 1 - 0.88 * strip.see / 100))
    }
}
