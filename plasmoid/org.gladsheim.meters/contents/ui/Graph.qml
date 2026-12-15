// A small history graph on a faint grid: one or two series, filled areas.
// series: [[values…], [values…]]; max: top of the scale (0 = from the data).
import QtQuick
import org.kde.kirigami as Kirigami

Canvas {
    id: graph
    property var series: []
    property real max: 0
    property int length: 120
    property int tick: 0
    // first series in the theme colour (read / download), second in the text colour (write / upload)
    readonly property var colours: [Kirigami.Theme.highlightColor, Kirigami.Theme.textColor]

    onTickChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const w = width, h = height;
        // grid
        ctx.strokeStyle = Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08);
        ctx.lineWidth = 1;
        for (let i = 1; i < 4; i++) {
            ctx.beginPath(); ctx.moveTo(0, Math.round(h * i / 4) + 0.5); ctx.lineTo(w, Math.round(h * i / 4) + 0.5); ctx.stroke();
        }
        for (let i = 1; i < 6; i++) {
            ctx.beginPath(); ctx.moveTo(Math.round(w * i / 6) + 0.5, 0); ctx.lineTo(Math.round(w * i / 6) + 0.5, h); ctx.stroke();
        }
        let top = max;
        if (top <= 0) {
            top = 1;
            series.forEach(s => s.forEach(v => { if (v > top) top = v; }));
            top *= 1.15;
        }
        series.forEach((s, k) => {
            if (!s.length) return;
            const c = colours[k % colours.length];
            const step = w / (length - 1);
            const x0 = w - (s.length - 1) * step;
            ctx.beginPath();
            ctx.moveTo(x0, h);
            s.forEach((v, i) => ctx.lineTo(x0 + i * step, h - Math.min(1, v / top) * (h - 2)));
            ctx.lineTo(w, h);
            ctx.closePath();
            ctx.fillStyle = Qt.rgba(c.r, c.g, c.b, 0.22);
            ctx.fill();
            ctx.beginPath();
            s.forEach((v, i) => {
                const x = x0 + i * step, y = h - Math.min(1, v / top) * (h - 2);
                if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
            });
            ctx.strokeStyle = c;
            ctx.lineWidth = 1.5;
            ctx.stroke();
        });
    }
}
