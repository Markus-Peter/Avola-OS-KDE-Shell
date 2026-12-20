// A shooting star of a living wallpaper (motion-1 particle "meteor", Midgard 2026.12.4).
// As the reference player (claude/midgard-motion-1-reference-player.md): the first one 2–6 s after
// start; each picks a start in `area` (shares of the screen), an angle, a speed and a length; the
// head moves speed·F px/s for duration_s (time × sp); the streak runs from transparent at the tail
// to the accent at the head, width·F wide, alpha 1 − q² (q = age / duration); the next one comes
// rand(every_s) / sp seconds later.
import QtQuick

Item {
    id: m
    property var spec: ({})
    property real sp: 1
    property real fs: 1
    property color accent: "white"
    readonly property color tint: m.spec.colour && m.spec.colour !== "accent" ? m.spec.colour : m.accent
    property bool running: true

    property real wait: 2 + Math.random() * 4      // seconds until the next one
    property bool on: false
    property real age: 0
    property real sx: 0
    property real sy: 0
    property real ang: 0
    property real v: 0
    property real len: 0

    function rnd(r) { return r && r.length === 2 ? r[0] + Math.random() * (r[1] - r[0]) : Number(r || 0); }

    FrameAnimation {
        running: m.running && m.visible
        onTriggered: {
            const dt = Math.min(0.1, frameTime);
            if (!m.on) {
                m.wait -= dt;
                if (m.wait > 0) return;
                const a = m.spec.area || [0, 0, 1, 0.3];
                m.sx = (a[0] + Math.random() * (a[2] - a[0])) * m.width;
                m.sy = (a[1] + Math.random() * (a[3] - a[1])) * m.height;
                m.ang = m.rnd(m.spec.angle_deg || [20, 40]) * Math.PI / 180;
                m.v = m.rnd(m.spec.speed || [500, 580]) * m.fs;
                m.len = m.rnd(m.spec.length || [120, 320]) * m.fs;
                m.age = 0;
                m.on = true;
                return;
            }
            m.age += dt * m.sp;
            const dur = m.spec.duration_s || 0.9;
            if (m.age > dur) {
                m.on = false;
                m.wait = m.rnd(m.spec.every_s || [6, 20]) / Math.max(0.05, m.sp);
            }
        }
    }

    // the streak: its right end is the head
    Rectangle {
        readonly property real dur: m.spec.duration_s || 0.9
        readonly property real q: Math.min(1, m.age / dur)
        readonly property real moved: m.v * Math.min(m.age, dur)
        visible: m.on
        width: m.len
        height: Math.max(1, (m.spec.width || 3.2) * m.fs)
        radius: height / 2
        antialiasing: true
        opacity: 1 - q * q
        x: m.sx + Math.cos(m.ang) * moved - width
        y: m.sy + Math.sin(m.ang) * moved - height / 2
        transformOrigin: Item.Right
        rotation: m.ang * 180 / Math.PI
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(m.tint.r, m.tint.g, m.tint.b, 0) }
            GradientStop { position: 1.0; color: m.tint }
        }
    }
}
