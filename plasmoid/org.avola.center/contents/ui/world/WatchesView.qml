// V3 Watches: a DayWatch per place – 2 × 2 for up to 4 places, 3 columns for more.
import QtQuick

Item {
    id: v
    property var clock
    readonly property int n: clock.items.length
    readonly property int cols: n <= 1 ? 1 : n <= 4 ? 2 : 3
    readonly property int rows: Math.max(1, Math.ceil(n / cols))
    readonly property real cellW: width / cols
    readonly property real cellH: height / rows
    // the watch's radius: fits its cell with the name and note under it
    readonly property real r: Math.max(20, Math.min(cellW / 2.5, cellH / 2.75))
    Repeater {
        model: clock.items
        DayWatch {
            required property var modelData
            required property int index
            x: (index % v.cols) * v.cellW + (v.cellW - width) / 2
            y: Math.floor(index / v.cols) * v.cellH + (v.cellH - height) / 2
            r: v.r
            item: modelData
            pal: clock.pal
            minuteMs: clock.minuteMs
            editing: clock.editing
            onRemove: (i) => clock.removeAt(i)
        }
    }
}
