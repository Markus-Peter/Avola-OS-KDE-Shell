// A folder slideshow for the focus blur (KDE's own slideshow can't take a filter): pictures of one
// folder, sorted or random, every `interval` seconds, cross-faded. avola-wallpaper's ◀ ▶ set `start`
// and bump `tick` to jump to a picture.
// VM 2026-12-20: listed with Qt's FolderListModel (the shell reader could be killed before it answered).
import QtQuick
import Qt.labs.folderlistmodel

Item {
    id: sv
    property string folder: ""
    property int interval: 1800           // seconds
    property bool random: false
    property string start: ""
    property int tick: 0
    property var files: []
    property int index: 0

    function jump() {
        const i = files.indexOf(start);
        index = i >= 0 ? i : 0;
        timer.restart();
    }
    function load() {
        const list = [];
        for (let i = 0; i < model.count; i++) {
            const f = String(model.get(i, "filePath"));
            if (/\.(jpe?g|png|webp|avif|jxl|bmp|heic|heif|gif)$/i.test(f)) list.push(f);
        }
        files = list.sort((a, b) => a.toLowerCase() < b.toLowerCase() ? -1 : 1);
        jump();
    }
    onTickChanged: jump()
    onStartChanged: jump()
    FolderListModel {
        id: model
        folder: sv.folder ? "file://" + sv.folder : ""
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: if (status === FolderListModel.Ready) sv.load()
        onCountChanged: if (status === FolderListModel.Ready) sv.load()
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
