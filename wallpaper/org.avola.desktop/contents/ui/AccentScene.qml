// An accent wallpaper (package format accent-layer-1; claude/supernova-accent-wallpapers-watch-handover.md):
// picture = base + KDE's accent colour × grey layer, live – one package fits every accent, dark and light.
// The size with the screen's shape is picked and cropped to fill, like KDE's own picture wallpaper.
// scene.json gives the watch's place per size ([cx, cy, R] in px of that picture).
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

    property var info: null                // scene.json
    property var sizes: []                 // ["3840x2160", …] from contents/images
    readonly property string size: pickSize(sizes, width, height)
    readonly property int picW: size ? parseInt(size.split("x")[0]) : 1
    readonly property int picH: size ? parseInt(size.split("x")[1]) : 1
    readonly property real fill: Math.max(width / picW, height / picH)      // crop to fill
    readonly property string root: pkg ? "file://" + pkg + "/contents" : ""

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
    onPkgChanged: if (pkg) reader.connectSource(": " + (++runs) + "; cat " + q(pkg + "/contents/scene.json")
        + "; echo; echo SIZES=$(ls " + q(pkg + "/contents/images") + " | sed -n 's/\\.jpg$//p' | tr '\\n' ' ')")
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
        ShaderEffect {
            anchors.fill: parent
            visible: scene.pictureOn && baseImg.status === Image.Ready && layerImg.status === Image.Ready
            property variant baseImage: baseImg
            property variant accentLayer: layerImg
            property color accent: scene.accent
            fragmentShader: Qt.resolvedUrl("../shaders/accent.frag.qsb")
            Behavior on accent { ColorAnimation { duration: 400 } }
        }

        // the watch, where scene.json puts it for this size
        WatchFace {
            readonly property var at: scene.info && scene.info.watch && scene.info.watch.at
                                      ? scene.info.watch.at[scene.size] : null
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
