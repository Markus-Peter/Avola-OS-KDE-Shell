// One picture for the focus blur (Avola Desktop shows it while Focus blur is on – KDE's own picture
// wallpaper has no filter): a file, or a KDE wallpaper package (contents/images[_dark]/<W>x<H>.<ext>,
// the size with the screen's shape, the dark one when the colour scheme is dark). Crop to fill.
import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    id: pv
    property string path: ""
    property bool dark: true
    property var light: []
    property var darkList: []
    readonly property bool isPackage: light.length > 0 || darkList.length > 0
    readonly property var pool: dark && darkList.length ? darkList : light
    readonly property string file: !path ? "" : !isPackage ? path
        : path + (dark && darkList.length ? "/contents/images_dark/" : "/contents/images/") + pick(pool, width, height)

    function pick(list, w, h) {
        if (!list.length) return "";
        const want = Math.log(Math.max(1, w) / Math.max(1, h));
        let best = list[0], bestD = 1e9, bestW = 0;
        list.forEach(n => {
            const m = n.match(/^(\d+)x(\d+)\./);
            if (!m) return;
            const W = +m[1], H = +m[2], d = Math.round(Math.abs(Math.log(W / H) - want) * 100);
            if (d < bestD || (d === bestD && W > bestW)) { best = n; bestD = d; bestW = W; }
        });
        return best;
    }
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    onPathChanged: {
        light = []; darkList = [];
        if (path) reader.connectSource("[ -d " + q(path) + " ] && { ls " + q(path + "/contents/images")
            + " 2>/dev/null; echo ---; ls " + q(path + "/contents/images_dark") + " 2>/dev/null; }; echo .")
    }
    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const parts = String(data["stdout"] || "").split("---");
            const names = t => (t || "").split("\n").map(s => s.trim()).filter(s => /^\d+x\d+\.(jpe?g|png|webp)$/i.test(s));
            pv.light = parts.length > 1 ? names(parts[0]) : [];
            pv.darkList = parts.length > 1 ? names(parts[1]) : [];
            reader.disconnectSource(source);
        }
    }
    CrossfadeImage {
        anchors.fill: parent
        fadeDuration: 600
        source: pv.file ? "file://" + pv.file : ""
    }
}
