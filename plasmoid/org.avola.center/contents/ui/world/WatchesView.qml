// V3 Watches: a DayWatch per place, in the grid that gives the biggest watches
// (8 places in the wide world clock: 4 × 2).
import QtQuick

Item {
    id: v
    property var clock
    readonly property int n: clock.items.length
    function radius(c) { return Math.min(width / c / 2.5, height / Math.ceil(n / c) / 2.75); }
    // the grid with the biggest watches – but a full grid wins when its watches are at most 15 % smaller
    // (8 places: 4 × 2 rather than 3 × 3 with a gap)
    readonly property int cols: {
        let best = 1;
        for (let c = 2; c <= Math.max(1, n); c++) if (radius(c) > radius(best) + 0.5) best = c;
        const gaps = c => Math.ceil(n / c) * c - n;
        let pick = best;
        for (let c = 1; c <= Math.max(1, n); c++)
            if (gaps(c) < gaps(pick) && radius(c) >= radius(best) * 0.85) pick = c;
        return pick;
    }
    readonly property int rows: Math.max(1, Math.ceil(n / cols))
    readonly property real cellW: width / cols
    // rows stay together in the middle (4 × 2 would otherwise leave a wide gap between them)
    readonly property real cellH: Math.min(height / rows, r * 2.9)
    readonly property real offsetY: (height - cellH * rows) / 2
    // the watch's radius: fits its cell with the name and note under it
    readonly property real r: Math.max(20, Math.min(cellW / 2.5, height / rows / 2.75))
    Repeater {
        model: clock.items
        DayWatch {
            required property var modelData
            required property int index
            x: (index % v.cols) * v.cellW + (v.cellW - width) / 2
            y: v.offsetY + Math.floor(index / v.cols) * v.cellH + (v.cellH - height) / 2
            r: v.r
            item: modelData
            pal: clock.pal
            minuteMs: clock.minuteMs
            editing: clock.editing
            onRemove: (i) => clock.removeAt(i)
        }
    }
}
