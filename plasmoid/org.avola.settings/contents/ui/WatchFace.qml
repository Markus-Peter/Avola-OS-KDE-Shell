// The watch in an accent wallpaper (Supernova 2026.12.4+; claude/supernova-accent-wallpapers-watch-handover.md §2).
// Drawn live in KDE's accent colour, centred on this item. Everything is measured in R (the watch radius)
// and k (line widths, dots: the picture's short side / 1080, both already scaled to the screen).
// Hands start at the centre and point one way only – no tail behind the centre (Markus).
// The same file is in the Avola settings widget for its live preview (tests/watch-copies-test.sh).
import QtQuick

Canvas {
    id: face
    property real radius: 100       // R
    property real k: 1
    property string style: "hands"        // hands | comets | orbits | stars
    property bool stars: true             // hour stars (for "stars" = show the hours that are not now)
    property bool seconds: false
    property color accent: "#E5383B"
    property bool dark: true
    property date now: new Date()
    property bool active: visible         // the settings preview sets it: it is drawn inside a hidden layer
    readonly property color white: dark ? "#FFFFFF" : "#28282D"

    // big enough for the stars at 1.08 R plus their glow
    width: 2 * (1.08 * radius + 30 * k)
    height: width
    renderStrategy: Canvas.Cooperative

    Timer {
        // every second with the seconds spark, else at the start of each minute
        interval: face.seconds ? 1000 : Math.max(1000, (60 - new Date().getSeconds()) * 1000)
        running: face.active
        repeat: true
        triggeredOnStart: true
        onTriggered: { face.now = new Date(); face.requestPaint(); }
    }
    onStyleChanged: requestPaint()
    onStarsChanged: requestPaint()
    onSecondsChanged: requestPaint()
    onAccentChanged: requestPaint()
    onDarkChanged: requestPaint()
    onRadiusChanged: requestPaint()

    function rgba(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }

    onPaint: {
        const g = getContext("2d");
        g.reset();
        g.clearRect(0, 0, width, height);
        const cx = width / 2, cy = height / 2, R = face.radius, k = face.k;
        const t = face.now;
        const hourA = ((t.getHours() % 12) + t.getMinutes() / 60) * 30;
        const minA = t.getMinutes() * 6 + (face.seconds ? t.getSeconds() / 10 : 0);
        const secA = t.getSeconds() * 6;
        function pt(angle, r) {                 // 12 o'clock = up
            const a = (angle - 90) * Math.PI / 180;
            return [cx + Math.cos(a) * r, cy + Math.sin(a) * r];
        }
        function glow(colour, sigma) {          // a soft Gaussian glow at ~50 %
            g.shadowColor = face.rgba(colour, 0.5);
            g.shadowBlur = sigma * 2;
            g.shadowOffsetX = 0; g.shadowOffsetY = 0;
        }
        function noGlow() { g.shadowBlur = 0; g.shadowColor = "transparent"; }
        function line(angle, len, w, colour, sigma) {
            const p = pt(angle, len);
            if (sigma) glow(colour, sigma); else noGlow();
            g.strokeStyle = colour; g.lineWidth = w; g.lineCap = "round";
            g.beginPath(); g.moveTo(cx, cy); g.lineTo(p[0], p[1]); g.stroke();
        }
        function dot(x, y, r, colour, sigma) {
            if (sigma) glow(colour, sigma); else noGlow();
            g.fillStyle = colour;
            g.beginPath(); g.arc(x, y, r, 0, 2 * Math.PI); g.fill();
        }
        function circle(r, w, colour) {
            noGlow();
            g.strokeStyle = colour; g.lineWidth = w;
            g.beginPath(); g.arc(cx, cy, r, 0, 2 * Math.PI); g.stroke();
        }
        const acc = face.accent, white = face.white;

        // hour stars (A, B, C): twelve soft dots at 1.08 R, the quarters bigger
        if (face.stars && face.style !== "stars") {
            for (let h = 0; h < 12; h++) {
                const p = pt(h * 30, 1.08 * R);
                dot(p[0], p[1], (h % 3 === 0 ? 3 : 2) * k, white, 4 * k);
            }
        }

        if (face.style === "hands") {                       // A · Hands
            line(hourA, 0.55 * R, 4 * k, acc, 10 * k);
            line(minA, 0.85 * R, 2 * k, acc, 10 * k);
            dot(cx, cy, 6 * k, acc, 10 * k);
        } else if (face.style === "comets") {               // B · Comets
            line(hourA, 0.55 * R, 2 * k, face.rgba(acc, 0.55), 0);
            let p = pt(hourA, 0.55 * R); dot(p[0], p[1], 7 * k, acc, 16 * k);
            line(minA, 0.88 * R, 1 * k, face.rgba(acc, 0.55), 0);
            p = pt(minA, 0.88 * R); dot(p[0], p[1], 5 * k, acc, 12 * k);
        } else if (face.style === "orbits") {               // C · Orbits
            circle(0.5 * R, 1 * k, face.rgba(acc, 0.35));
            circle(0.9 * R, 1 * k, face.rgba(acc, 0.35));
            let p = pt(hourA, 0.5 * R); dot(p[0], p[1], 9 * k, acc, 16 * k);
            p = pt(minA, 0.9 * R); dot(p[0], p[1], 6 * k, acc, 12 * k);
        } else {                                            // D · Hour stars
            const cur = t.getHours() % 12;
            for (let h = 0; h < 12; h++) {
                const p = pt(h * 30, 1.0 * R);
                if (h === cur) dot(p[0], p[1], 6 * k, acc, 18 * k);
                else if (face.stars) dot(p[0], p[1], 2 * k, white, 4 * k);
            }
            line(minA, 0.8 * R, 1 * k, face.rgba(acc, 0.9), 6 * k);
            dot(cx, cy, 4 * k, acc, 8 * k);
        }

        if (face.seconds) {                                 // a spark going round once a minute
            const p = pt(secA, 1.08 * R);
            dot(p[0], p[1], 3 * k, face.rgba(acc, 0.9), 8 * k);
        }
    }
}
