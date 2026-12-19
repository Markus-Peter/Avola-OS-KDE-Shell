// The menu's slider (Markus 2026-12-19: "sleek, without those markings" – every slider in the
// menu looks like this): KDE's own Plasma slider without a step size, so Plasma draws no tick
// marks; `v` is the value rounded to `step`.
//   Sleek { from: 24; to: 64; step: 2; onMoved…; onPressedChanged: if (!pressed) use(v) }
import QtQuick
import org.kde.plasma.components as PlasmaComponents

PlasmaComponents.Slider {
    property real step: 1
    readonly property int v: Math.round(value / step) * step
    stepSize: 0
}
