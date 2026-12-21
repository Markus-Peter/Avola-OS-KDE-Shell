// An accent wallpaper (package format accent-layer-1; claude/supernova-accent-wallpapers-watch-handover.md):
// picture = base + KDE's accent colour × grey layer, live – one package fits every accent, dark and light.
// The size with the screen's shape is picked and cropped to fill, like KDE's own picture wallpaper.
// scene.json gives the watch's place per size ([cx, cy, R] in px of that picture).
// Living wallpapers (motion-1, Midgard 2026.12.4; claude/midgard-2026-12-4-shell-handover.md §3):
// the same picture, moved by the motion layer (motion.frag: flow + pulse), with rain / snow drawn
// on the GPU (particles.frag) and shooting stars as a small item. Motion off = the still picture.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Item {
    id: scene
    property string pkg: ""               // the package folder (absolute)
    property bool dark: true
    property color accent: Kirigami.Theme.highlightColor
    property bool watch: true
    property string watchStyle: "hands"
    property bool watchStars: true
    property bool watchSeconds: false
    property bool pictureOn: true          // false: only the watch (drawn sharp above the focus blur)
    property bool watchOn: true            // false: no watch here (the focus blur's copy draws it)
    property bool motionOn: true           // living wallpapers: moving (true) or still
    property real speed: 0.5               // 0…1, default 0.5 → sp = 0.2 + 1.6 × speed (1.0)
    property real strength: 0.5            // 0…1, default 0.5 → st = 0.3 + 1.4 × strength (1.0)

    property var info: null                // scene.json
    property var sizes: []                 // ["3840x2160", …] from contents/images
    readonly property string size: pickSize(sizes, width, height)
    readonly property int picW: size ? parseInt(size.split("x")[0]) : 1
    readonly property int picH: size ? parseInt(size.split("x")[1]) : 1
    readonly property real fill: Math.max(width / picW, height / picH)      // crop to fill
    readonly property string root: pkg ? "file://" + pkg + "/contents" : ""
    readonly property string modeName: dark ? "dark" : "light"

    // --- motion-1 ---------------------------------------------------------------------------
    readonly property var motion: info && info.motion && info.motion.format === "motion-1" ? info.motion : null
    readonly property var flow: Object.assign({ amp_px: 7, scale_px: 352, speed_px: 10 }, motion ? motion.flow : {})
    readonly property var pulse: Object.assign({ rate_hz: 0.36, depth: 0.45 }, motion ? motion.pulse : {})
    readonly property var parts: motion && motion.particles ? (motion.particles[modeName] || []) : []
    readonly property real sp: 0.2 + 1.6 * Math.max(0, Math.min(1, speed))
    readonly property real st: 0.3 + 1.4 * Math.max(0, Math.min(1, strength))
    readonly property real fScale: Math.max(1, width) / 1920          // px of a 1920-wide picture → px
    property string motionDir: ""          // the motion layer as two opaque pictures (avola-motion-split)
    readonly property bool living: !!motion && motionOn && pictureOn && motionDir !== "" && visible
    // time, added up with the speed (a speed change never jumps): kept small, the shaders repeat
    property real flowCells: 0             // ∫ sp dt · speed_px / scale_px, wraps at 32 cells per 1000
    property real pulsePhase: 0            // fract(∫ sp dt · rate_hz)
    property real fallT: 0                 // ∫ sp dt, mod 600 s (particles.frag PERIOD)
    property real swayT: 0                 // 0.7 · real time, mod 2π
    FrameAnimation {
        running: scene.living
        onTriggered: {
            const dt = Math.min(0.1, frameTime), d = dt * scene.sp;
            // the noise repeats every 32 cells in x and y; along a slanted flow direction it
            // doesn't, so flowCells only wraps after 32 000 cells (days of motion)
            scene.flowCells = (scene.flowCells + d * scene.flow.speed_px / Math.max(1, scene.flow.scale_px)) % 32000;
            scene.pulsePhase = (scene.pulsePhase + d * scene.pulse.rate_hz) % 1;
            scene.fallT = (scene.fallT + d) % 600;
            scene.swayT = (scene.swayT + 0.7 * dt) % (2 * Math.PI);
        }
    }
    onModeNameChanged: splitMotion()
    onSizeChanged: splitMotion()
    onMotionChanged: splitMotion()
    function splitMotion() {
        motionDir = "";
        if (!motion || !size || !pkg) return;
        splitter.connectSource(": " + (++runs) + "; avola-motion-split " + q(pkg) + " " + modeName + " " + size);
    }
    P5Support.DataSource {
        id: splitter
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const out = String(data["stdout"] || "").trim();
            if (out !== "" && Number(data["exit code"]) === 0) scene.motionDir = "file://" + out;
            splitter.disconnectSource(source);
        }
    }

    // the closest shape; among equal shapes the smallest that covers the screen, else the biggest
    function pickSize(list, w, h) {
        if (!list || !list.length || w <= 0 || h <= 0) return list && list.length ? list[0] : "";
        const want = Math.log(w / h);
        let best = "", bestD = 1e9, bestPx = 0;
        const dpr = Screen.devicePixelRatio || 1;
        list.forEach(s => {
            const p = s.split("x"), W = parseInt(p[0]), H = parseInt(p[1]);
            if (!W || !H) return;
            const d = Math.round(Math.abs(Math.log(W / H) - want) * 100);
            const covers = W >= w * dpr && H >= h * dpr;
            const better = d < bestD
                || (d === bestD && covers && (bestPx < w * dpr || W < bestPx))
                || (d === bestD && !covers && bestPx < w * dpr && W > bestPx);
            if (better) { best = s; bestD = d; bestPx = W; }
        });
        return best;
    }

    // read scene.json and the picture sizes (the folder comes from our own settings)
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    property int runs: 0
    function readPkg() {
        if (pkg) reader.connectSource(": " + (++runs) + "; cat " + q(pkg + "/contents/scene.json")
            + "; echo; echo SIZES=$(ls " + q(pkg + "/contents/images") + " | sed -n 's/\\.jpg$//p' | tr '\\n' ' ')");
    }
    onPkgChanged: readPkg()
    // also at the start: QML runs no change handler for a property's first value, so with Package
    // already in the config (every Plasma start / login) nothing was read and the desktop stayed
    // blank (VM 2026-12-21)
    Component.onCompleted: readPkg()
    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const out = String(data["stdout"] || "");
            const at = out.lastIndexOf("SIZES=");
            try { scene.info = JSON.parse(out.substring(0, at)); } catch (e) { scene.info = null; }
            scene.sizes = at >= 0 ? out.substring(at + 6).trim().split(/\s+/).filter(s => /^\d+x\d+$/.test(s)) : [];
            reader.disconnectSource(source);
        }
    }

    Item {
        id: frame
        width: scene.picW * scene.fill
        height: scene.picH * scene.fill
        anchors.centerIn: parent

        Image {
            id: baseImg
            anchors.fill: parent
            visible: false
            asynchronous: true
            cache: false
            source: scene.size ? scene.root + (scene.dark ? "/images_dark/" : "/images/") + scene.size + ".jpg" : ""
        }
        Image {
            id: layerImg
            anchors.fill: parent
            visible: false
            asynchronous: true
            cache: false
            source: scene.size ? scene.root + "/accent/" + (scene.dark ? "dark" : "light") + "/" + scene.size + ".jpg" : ""
        }
        readonly property bool ready: scene.pictureOn && baseImg.status === Image.Ready && layerImg.status === Image.Ready
        readonly property bool moving: scene.living && motionRgbImg.status === Image.Ready && motionAImg.status === Image.Ready
        ShaderEffect {
            anchors.fill: parent
            visible: frame.ready && !frame.moving
            property variant baseImage: baseImg
            property variant accentLayer: layerImg
            property color accent: scene.accent
            fragmentShader: Qt.resolvedUrl("../shaders/accent.frag.qsb")
            Behavior on accent { ColorAnimation { duration: 400 } }
        }

        // --- a living wallpaper: the motion layer (quarter size, sampled smoothly) --------------
        Image {
            id: motionRgbImg
            anchors.fill: parent
            visible: false
            asynchronous: true
            cache: false
            source: scene.living ? scene.motionDir + "/" + scene.size + "-rgb.png" : ""
        }
        Image {
            id: motionAImg
            anchors.fill: parent
            visible: false
            asynchronous: true
            cache: false
            source: scene.living ? scene.motionDir + "/" + scene.size + "-a.png" : ""
        }
        ShaderEffect {
            anchors.fill: parent
            visible: frame.ready && frame.moving
            property variant baseImage: baseImg
            property variant accentLayer: layerImg
            property variant motionRgb: motionRgbImg
            property variant motionA: motionAImg
            property color accent: scene.accent
            property size frameSize: Qt.size(width, height)
            property real amp: scene.flow.amp_px * scene.fScale * scene.st
            property real scale: Math.max(1, scene.flow.scale_px * scene.fScale)
            property real flowCells: scene.flowCells
            property real depth: scene.pulse.depth * scene.st
            property real pulsePhase: scene.pulsePhase
            fragmentShader: Qt.resolvedUrl("../shaders/motion.frag.qsb")
            Behavior on accent { ColorAnimation { duration: 400 } }
        }

        // the watch, where scene.json puts it for this size – per mode where the scene has it
        // (Midgard: night and day put it in different calm spots, watch.at_by_mode)
        // --- particles: rain and snow on the GPU, shooting stars as items (screen-sized, over the
        // picture, under the watch – as the reference player draws them)
        Repeater {
            model: frame.moving ? scene.parts.filter(p => p.kind === "rain" || p.kind === "snow") : []
            ShaderEffect {
                required property var modelData
                x: (frame.width - scene.width) / 2
                y: (frame.height - scene.height) / 2
                width: scene.width
                height: scene.height
                blending: true
                property color colour: modelData.colour || "#FFFFFF"
                property size screenSize: Qt.size(width, height)
                property real kind: modelData.kind === "rain" ? 1 : 2
                property real fallT: scene.fallT
                property real swayT: scene.swayT
                property real fScale: scene.fScale
                property real angle: (modelData.angle_deg !== undefined ? modelData.angle_deg : 90) * Math.PI / 180
                property real density: modelData.density || 0
                property point widthRange: modelData.kind === "rain" ? Qt.point(modelData.width[0], modelData.width[1])
                                                                      : Qt.point(modelData.size[0], modelData.size[1])
                property point lengthRange: modelData.length ? Qt.point(modelData.length[0], modelData.length[1]) : Qt.point(0, 0)
                property point speedRange: Qt.point(modelData.speed[0], modelData.speed[1])
                property real sway: modelData.sway || 0
                property real alpha: modelData.alpha !== undefined ? modelData.alpha : 1
                fragmentShader: Qt.resolvedUrl("../shaders/particles.frag.qsb")
            }
        }
        Repeater {
            model: frame.moving ? scene.parts.filter(p => p.kind === "meteor") : []
            Meteor {
                required property var modelData
                x: (frame.width - scene.width) / 2
                y: (frame.height - scene.height) / 2
                width: scene.width
                height: scene.height
                spec: modelData
                sp: scene.sp
                fs: scene.fScale
                accent: scene.accent
                running: frame.moving
            }
        }

        WatchFace {
            readonly property var w: scene.info && scene.info.watch ? scene.info.watch : null
            readonly property var at: !w ? null
                : (w.at_by_mode && w.at_by_mode[scene.modeName] && w.at_by_mode[scene.modeName][scene.size])
                  ? w.at_by_mode[scene.modeName][scene.size] : (w.at ? w.at[scene.size] : null)
            visible: scene.watchOn && scene.watch && !!at && baseImg.status === Image.Ready
            radius: at ? at[2] * scene.fill : 100
            k: Math.min(scene.picW, scene.picH) / 1080 * scene.fill
            x: at ? at[0] * scene.fill - width / 2 : 0
            y: at ? at[1] * scene.fill - height / 2 : 0
            style: scene.watchStyle
            stars: scene.watchStars
            seconds: scene.watchSeconds
            accent: scene.accent
            dark: scene.dark
        }
    }
}
