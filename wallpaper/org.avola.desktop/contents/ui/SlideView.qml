// A folder slideshow for the focus blur (KDE's own slideshow can't take a filter): pictures of one
// folder, sorted or random, every `interval` seconds, cross-faded. avola-wallpaper's ◀ ▶ set `start`
// and bump `tick` to jump to a picture.
import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    id: sv
    property string folder: ""
    property int interval: 1800           // seconds
    property bool random: false
    property string start: ""
    property int tick: 0
    property var files: []
    property int index: 0

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    function load() {
        if (folder) reader.connectSource("find " + q(folder) + " -maxdepth 1 -type f 2>/dev/null; echo .");
    }
    function jump() {
        const i = files.indexOf(start);
        index = i >= 0 ? i : 0;
        timer.restart();
    }
    onFolderChanged: load()
    onTickChanged: jump()
    onStartChanged: jump()
    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const list = String(data["stdout"] || "").split("\n").map(s => s.trim())
                .filter(s => /\.(jpe?g|png|webp|avif|jxl|bmp|heic|heif|gif)$/i.test(s))
                .sort((a, b) => a.toLowerCase() < b.toLowerCase() ? -1 : 1);
            sv.files = list;
            sv.jump();
            reader.disconnectSource(source);
        }
    }
    Timer {
        id: timer
        interval: Math.max(60, sv.interval) * 1000
        running: sv.files.length > 1
        repeat: true
        onTriggered: {
            if (sv.random) {
                let n = sv.index;
                while (sv.files.length > 1 && n === sv.index) n = Math.floor(Math.random() * sv.files.length);
                sv.index = n;
            } else {
                sv.index = (sv.index + 1) % sv.files.length;
            }
        }
    }
    CrossfadeImage {
        anchors.fill: parent
        source: sv.files.length ? "file://" + sv.files[sv.index % sv.files.length] : ""
    }
}
