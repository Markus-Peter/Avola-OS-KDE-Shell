// One picture for the focus blur (Avola Desktop shows it while Focus blur is on – KDE's own picture
// wallpaper has no filter): a file, or a KDE wallpaper package (contents/images[_dark]/<W>x<H>.<ext>,
// the size with the screen's shape, the dark one when the colour scheme is dark). Crop to fill.
// VM 2026-12-20: the folders are listed with Qt's FolderListModel – the shell reader (executable
// engine) could be killed before it answered, and then the folder itself went into Image.source
// ("Cannot open"). A folder never goes into Image.source now: the picture stays empty until known.
import QtQuick
import Qt.labs.folderlistmodel

Item {
    id: pv
    property string path: ""
    property bool dark: true
    readonly property bool isFile: /\.(jpe?g|png|webp|avif|jxl|bmp|heic|heif|gif|svg)$/i.test(path)
    readonly property bool isPackage: path !== "" && !isFile
    property var light: []
    property var darkList: []
    readonly property var pool: dark && darkList.length ? darkList : light
    readonly property string file: !path ? "" : isFile ? path
        : pool.length ? path + (pool === darkList ? "/contents/images_dark/" : "/contents/images/") + pick(pool, width, height)
        : ""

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
    function names(model) {
        const out = [];
        for (let i = 0; i < model.count; i++) {
            const n = String(model.get(i, "fileName"));
            if (/^\d+x\d+\.(jpe?g|png|webp|avif|jxl)$/i.test(n)) out.push(n);
        }
        return out;
    }
    FolderListModel {
        id: lightModel
        folder: pv.isPackage ? "file://" + pv.path + "/contents/images" : ""
        showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready) pv.light = pv.names(lightModel)
        onCountChanged: if (status === FolderListModel.Ready) pv.light = pv.names(lightModel)
    }
    FolderListModel {
        id: darkModel
        folder: pv.isPackage ? "file://" + pv.path + "/contents/images_dark" : ""
        showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready) pv.darkList = pv.names(darkModel)
        onCountChanged: if (status === FolderListModel.Ready) pv.darkList = pv.names(darkModel)
    }
    onPathChanged: { light = []; darkList = []; }
    CrossfadeImage {
        anchors.fill: parent
        fadeDuration: 600
        source: pv.file ? "file://" + pv.file : ""
    }
}
