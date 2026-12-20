// Avola Desktop – the wallpaper plugin of Avola OS KDE (id org.avola.desktop).
//
// v0.1 plays the Carved Yggdrasil scene: a dark and a light picture, and one glow
// layer per palette that lights the carving. Settings are in config.qml.
//
// Scene files come from the themes repo (packs/runes/scenes/yggdrasil): base-dark.jpg,
// base-light.jpg and glow-<slug>.png. The image build puts them in
// /usr/share/avola/scenes/yggdrasil. A copy in ~/.local/share/avola/scenes/yggdrasil
// is used first, so a scene can be tried without an image build.
//
// The active theme comes from ~/.local/state/avola/theme (written by avola-theme).
//
// Since 2026-12-20 it also shows accent wallpapers (format accent-layer-1, Supernova 2026.12.4+):
// with "Package" set, AccentScene.qml draws base + KDE's accent × layer live, with the watch
// (WatchFace.qml). avola-wallpaper sets Package and the watch settings, for the desktop and the
// lock screen. Without Package: the Yggdrasil scene as before.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import "../code/solar.js" as Solar
import "../code/palettes.js" as Palettes

WallpaperItem {
    id: root

    // --- settings -------------------------------------------------------------
    readonly property string appearance: root.configuration.Appearance      // scheme | light | dark | dynamic
    readonly property bool liveColours: root.configuration.LiveColours
    readonly property string pattern: root.configuration.ColourPattern      // accent | cycle | subset | breathing | random
    readonly property string colourWindow: root.configuration.ColourWindow  // always | night
    readonly property int secondsPerColour: Math.max(5, root.configuration.SecondsPerColour)
    readonly property real glowStrength: Math.max(0, Math.min(100, root.configuration.GlowStrength)) / 100

    function validSlug(slug) {
        return Palettes.SLUGS.indexOf(slug) >= 0 ? slug : Palettes.DEFAULT_SLUG;
    }

    // --- time and sun ---------------------------------------------------------
    property date clock: new Date()
    readonly property var sun: Solar.sunTimes(root.clock, root.configuration.Latitude, root.configuration.Longitude)
    readonly property bool night: Solar.isNight(root.clock, root.sun)

    // --- light or dark picture ------------------------------------------------
    readonly property real backgroundLuma: 0.299 * Kirigami.Theme.backgroundColor.r
                                         + 0.587 * Kirigami.Theme.backgroundColor.g
                                         + 0.114 * Kirigami.Theme.backgroundColor.b
    readonly property bool dark: {
        switch (root.appearance) {
        case "dark": return true;
        case "light": return false;
        case "dynamic": return root.night;
        default: return root.backgroundLuma < 0.5;   // follow the colour scheme
        }
    }

    // --- palettes and the colour cycle ----------------------------------------
    property string themeSlug: Palettes.DEFAULT_SLUG
    readonly property string fixedSlug: root.configuration.Palette !== ""
                                        ? root.validSlug(root.configuration.Palette)
                                        : root.themeSlug
    readonly property var subset: root.parseSubset(root.configuration.Colours)

    function parseSubset(text) {
        var list = String(text || "").split(",").map(s => s.trim())
                                      .filter(s => Palettes.SLUGS.indexOf(s) >= 0);
        return list.length > 0 ? list : Palettes.SLUGS;   // empty = all seven
    }

    readonly property bool windowOpen: root.colourWindow !== "night" || root.night
    readonly property bool active: root.liveColours && root.windowOpen
    // cycle / subset: the colour comes from the clock (as in the first prototype),
    // so every screen shows the same colour and a restart doesn't reset it
    readonly property bool blending: root.active && (root.pattern === "cycle" || root.pattern === "subset")
    readonly property bool randomPattern: root.active && root.pattern === "random"
    readonly property bool breathing: root.active && root.pattern === "breathing"

    readonly property var cycleList: root.pattern === "subset" ? root.subset : Palettes.SLUGS
    // 2.4 = 40 % of the way from colour 2 to colour 3 of cycleList
    property real phase: 0
    readonly property string blendFrom: root.cycleList[Math.floor(root.phase) % root.cycleList.length]
    readonly property string blendTo: root.cycleList[(Math.floor(root.phase) + 1) % root.cycleList.length]
    readonly property real blendAmount: root.phase - Math.floor(root.phase)

    Timer {
        // ~200 steps per colour, never faster than 25 fps, never slower than every 2 s
        interval: Math.max(40, Math.min(2000, root.secondsPerColour * 1000 / 200))
        running: root.blending
        repeat: true
        triggeredOnStart: true
        onTriggered: root.phase = (Date.now() / 1000 / root.secondsPerColour) % root.cycleList.length
    }

    // random: a new colour (never the same twice in a row) every SecondsPerColour,
    // cross-faded; each screen picks on its own
    property string randomSlug: ""
    Timer {
        interval: root.secondsPerColour * 1000
        running: root.randomPattern
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const pool = root.subset.filter(s => s !== root.randomSlug);
            root.randomSlug = pool.length > 0 ? pool[Math.floor(Math.random() * pool.length)] : root.fixedSlug;
        }
    }

    // the single glow colour when not blending (fixed accent, breathing, random, live colours off)
    readonly property string glowSlug: root.randomPattern && root.randomSlug !== "" ? root.randomSlug : root.fixedSlug

    // "Breathing": the glow layer pulses between 55 % and 100 %
    property real breathLevel: 1
    SequentialAnimation {
        running: root.breathing
        loops: Animation.Infinite
        NumberAnimation { target: root; property: "breathLevel"; to: 0.55; duration: 3000; easing.type: Easing.InOutSine }
        NumberAnimation { target: root; property: "breathLevel"; to: 1.0; duration: 3000; easing.type: Easing.InOutSine }
    }

    // --- system: scene folder and active theme -------------------------------
    property string sceneDir: ""
    readonly property string sceneUrl: root.sceneDir !== "" ? "file://" + root.sceneDir : ""

    // Prints SCENE=<folder> and THEME=<slug mode>. The user copy wins over the image copy.
    readonly property string shellCommand:
        'SCENE=$(d="${XDG_DATA_HOME:-$HOME/.local/share}/avola/scenes/yggdrasil"; '
        + '[ -f "$d/base-dark.jpg" ] && echo "$d" || echo /usr/share/avola/scenes/yggdrasil); '
        + 'echo "SCENE=$SCENE"; '
        + 'echo "THEME=$(cat "${XDG_STATE_HOME:-$HOME/.local/state}/avola/theme" 2>/dev/null)"; '
        + 'd="${XDG_CACHE_HOME:-$HOME/.cache}/avola"; mkdir -p "$d"; echo "STILL=$d/wallpaper-still.jpg"'

    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            root.readShell(String(data["stdout"] || ""));
            shell.disconnectSource(source);
        }
    }

    function readShell(out) {
        const lines = out.split("\n");
        for (let i = 0; i < lines.length; i++) {
            if (lines[i].indexOf("SCENE=") === 0) {
                root.sceneDir = lines[i].substring(6);
            } else if (lines[i].indexOf("STILL=") === 0) {
                root.stillPath = lines[i].substring(6);
            } else if (lines[i].indexOf("THEME=") === 0) {
                root.themeSlug = root.validSlug(lines[i].substring(6).split(" ")[0]);
            }
        }
    }

    // Every 30 s: the clock (sun, day/night) and the active theme
    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.clock = new Date();
            shell.connectSource(root.shellCommand);
        }
    }

    // --- what is shown: the Yggdrasil scene, an accent wallpaper, or (Focus blur on) a picture,
    // a folder slideshow, the picture of the day -----------------------------------------
    // Source: "" (scene) | accent | picture | slideshow | potd – written by avola-wallpaper
    readonly property string accentPackage: root.configuration.Package || ""
    readonly property string mode: root.configuration.Source || (root.accentPackage !== "" ? "accent" : "")

    Item {
        id: scene
        anchors.fill: parent
        // --- an accent wallpaper (Package set) --------------------------------------
        Rectangle {
            anchors.fill: parent
            visible: root.mode !== ""
            color: root.dark ? "#101114" : "#F4F4F6"   // until the pictures load (every source but the scene)
        }
        AccentScene {
            anchors.fill: parent
            visible: root.mode === "accent"
            pkg: root.accentPackage
            dark: root.dark
            watch: root.configuration.Watch
            watchStyle: root.configuration.WatchStyle
            watchStars: root.configuration.WatchStars
            watchSeconds: root.configuration.WatchSeconds
            watchOn: !root.blurOn          // with the focus blur the watch is drawn sharp above it
            // living wallpapers (motion-1): avola-wallpaper writes these
            motionOn: root.configuration.Motion !== false
            speed: root.configuration.MotionSpeed !== undefined ? root.configuration.MotionSpeed : 0.5
            strength: root.configuration.MotionStrength !== undefined ? root.configuration.MotionStrength : 0.5
        }

        // --- Focus blur sources (KDE's own plugins can't take a filter, so while it is on these
        // show what KDE's picture / slideshow / Picture of the Day would show) ------------
        PictureView {
            anchors.fill: parent
            visible: root.mode === "picture"
            path: root.mode === "picture" ? (root.configuration.Picture || "").replace(/^file:\/\//, "") : ""
            dark: root.dark
        }
        SlideView {
            anchors.fill: parent
            visible: root.mode === "slideshow"
            folder: root.mode === "slideshow" ? (root.configuration.SlidePaths || "").replace(/^file:\/\//, "").replace(/\/$/, "") : ""
            interval: root.configuration.SlideInterval || 1800
            random: root.configuration.SlideshowMode === 0
            start: (root.configuration.SlideStart || "").replace(/^file:\/\//, "")
            tick: root.configuration.SlideTick || 0
        }
        Loader {
            anchors.fill: parent
            active: root.mode === "potd"
            source: "BingView.qml"
            onLoaded: item.provider = Qt.binding(() => root.configuration.Provider || "bing")
        }

        // --- the picture ----------------------------------------------------------
        Rectangle {
            anchors.fill: parent
            visible: root.mode === ""
            color: root.dark ? "#161B29" : "#EEF0FF"   // Avola backgrounds, until a picture loads
        }

        // The base pictures are 2560x1440. The glow layers are 852x852 squares that
        // sit at (854, 294) in that frame (sizes checked in the themes repo, runes
        // branch). The frame is scaled like a crop-to-fill of the base, so the glow
        // lines up with the carving on any screen.
        readonly property real frameScale: Math.max(root.width / 2560, root.height / 1440)

        Item {
            id: frame
            visible: root.mode === ""
            width: 2560 * root.frameScale
            height: 1440 * root.frameScale
            anchors.centerIn: parent

            CrossfadeImage {
                anchors.fill: parent
                source: root.sceneUrl !== "" && root.mode === "" ? root.sceneUrl + (root.dark ? "/base-dark.jpg" : "/base-light.jpg") : ""
            }

            Item {
                x: 854 * root.frameScale
                y: 294 * root.frameScale
                width: 852 * root.frameScale
                height: 852 * root.frameScale
                opacity: root.breathing ? root.breathLevel : 1

                // one colour: fixed accent, breathing, random (cross-faded on change)
                CrossfadeImage {
                    anchors.fill: parent
                    visible: !root.blending
                    strength: root.glowStrength
                    source: root.sceneUrl !== "" && !root.blending ? root.sceneUrl + "/glow-" + root.glowSlug + ".png" : ""
                }

                // cycle / subset: the current colour, with the next one blending in over it
                Image {
                    anchors.fill: parent
                    visible: root.blending
                    source: root.sceneUrl !== "" && root.blending ? root.sceneUrl + "/glow-" + root.blendFrom + ".png" : ""
                    opacity: root.glowStrength
                    asynchronous: true
                    smooth: true
                }
                Image {
                    anchors.fill: parent
                    visible: root.blending && opacity > 0.001
                    source: root.sceneUrl !== "" && root.blending ? root.sceneUrl + "/glow-" + root.blendTo + ".png" : ""
                    opacity: root.glowStrength * root.blendAmount
                    asynchronous: true
                    smooth: true
                }
            }
        }
    }

    // --- A still of what is shown, for the Avola login (avola-login apply, Markus 2026-12-20) -------
    // Only while Avola Desktop draws something KDE's own wallpaper can't (accent / living wallpapers,
    // focus blur): a few seconds after a change, at most 1920 px wide.
    property string stillPath: ""
    readonly property string stillKey: root.mode + "|" + root.configuration.Package + "|" + root.configuration.Picture
        + "|" + Kirigami.Theme.highlightColor + "|" + root.dark + "|" + root.blurOn + "|" + root.configuration.BlurX
        + "|" + root.configuration.BlurY + "|" + root.configuration.BlurRadius + "|" + root.configuration.BlurLine
    onStillKeyChanged: stillTimer.restart()
    Timer {
        id: stillTimer
        interval: 4000
        onTriggered: {
            if (root.stillPath === "" || root.mode === "" || root.width < 2) return;
            const k = Math.min(1, 1920 / root.width);
            root.grabToImage(r => r.saveToFile(root.stillPath), Qt.size(Math.round(root.width * k), Math.round(root.height * k)));
        }
    }

    // --- Focus blur (Markus 2026-12-20), radial or linear (Lightroom-like) ------------------------
    // Radial: sharp in a circle, blurred outside. Linear: a horizontal line, one side blurred.
    // Centre, sharp radius and soft edge are shares (0…1; radius and edge of the screen's short side),
    // so they stay in place at any resolution. Strength 0…100 → up to 64 px of blur.
    // v0.4 (VM 2026-12-20, the desktop turned black): no own shader any more. The sharp scene stays
    // as it is; Qt's MultiEffect draws a blurred copy over it, cut by a mask (MultiEffect's own mask:
    // white = blurred, clear = sharp, soft edge = gradient). Works the same for every source – picture,
    // slideshow, Picture of the Day, accent wallpapers and, later, Midgard's moving ("living") scenes,
    // because the copy is live. The watch is drawn after it, so it stays sharp.
    readonly property bool blurOn: !!root.configuration.Blur
    readonly property bool blurLinear: root.configuration.BlurKind === "linear"
    readonly property real shortSide: Math.max(1, Math.min(width, height))
    readonly property real blurR: Math.max(0, root.configuration.BlurRadius) * shortSide
    readonly property real blurF: Math.max(1, root.configuration.BlurEdge * shortSide)
    ShaderEffectSource {
        id: sceneTex
        sourceItem: root.blurOn ? scene : null
        live: true
        hideSource: false
        visible: false
    }
    Item {
        id: blurMask
        anchors.fill: parent
        visible: false
        layer.enabled: root.blurOn
        // radial: clear inside blurR, white from blurR + blurF on (the gradient pads outwards)
        Shape {
            anchors.fill: parent
            visible: !root.blurLinear
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: root.configuration.BlurX * root.width
                    centerY: root.configuration.BlurY * root.height
                    centerRadius: root.blurR + root.blurF
                    focalX: centerX
                    focalY: centerY
                    focalRadius: 0
                    GradientStop { position: root.blurR / (root.blurR + root.blurF); color: "transparent" }
                    GradientStop { position: 1.0; color: "white" }
                }
                startX: 0; startY: 0
                PathLine { x: root.width; y: 0 }
                PathLine { x: root.width; y: root.height }
                PathLine { x: 0; y: root.height }
                PathLine { x: 0; y: 0 }
            }
        }
        // linear: a line at BlurLine; BlurSide top = blurred above it, bottom = below; the soft edge
        // runs from the line into the blurred side
        Rectangle {
            id: lineMask
            anchors.fill: parent
            visible: root.blurLinear
            readonly property real l: Math.max(0, Math.min(1, root.configuration.BlurLine))
            readonly property real e: root.blurF / Math.max(1, root.height)
            readonly property bool upper: root.configuration.BlurSide !== "bottom"
            gradient: Gradient {
                GradientStop { position: 0.0; color: lineMask.upper ? "white" : "transparent" }
                GradientStop { position: lineMask.upper ? Math.max(0, lineMask.l - lineMask.e) : lineMask.l; color: lineMask.upper ? "white" : "transparent" }
                GradientStop { position: lineMask.upper ? lineMask.l : Math.min(1, lineMask.l + lineMask.e); color: lineMask.upper ? "transparent" : "white" }
                GradientStop { position: 1.0; color: lineMask.upper ? "transparent" : "white" }
            }
        }
    }
    MultiEffect {
        anchors.fill: parent
        visible: root.blurOn
        source: sceneTex
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: Math.max(1, Math.round(64 * Math.max(0, Math.min(100, root.configuration.BlurStrength)) / 100))
        blurMultiplier: 0.5
        maskEnabled: true
        maskSource: blurMask
        maskThresholdMin: 0.5     // with spread 1: alpha 0 → sharp, 1 → fully blurred, linear between
        maskSpreadAtMin: 1.0     // the mask's alpha 0…1 = sharp…blurred (soft edge), not a hard cut
    }
    // the watch, sharp above the blur (accent wallpapers only)
    AccentScene {
        anchors.fill: parent
        visible: root.blurOn && root.mode === "accent"
        pictureOn: false
        watchOn: true
        pkg: root.blurOn && root.mode === "accent" ? root.accentPackage : ""
        dark: root.dark
        watch: root.configuration.Watch
        watchStyle: root.configuration.WatchStyle
        watchStars: root.configuration.WatchStars
        watchSeconds: root.configuration.WatchSeconds
    }
}
