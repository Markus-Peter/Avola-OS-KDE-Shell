// Picture of the day for the focus blur: KDE's own Picture of the Day backend (kdeplasma-addons,
// org.kde.plasma.wallpapers.potd – the same downloader KDE's wallpaper uses, KDE first), shown by
// Avola Desktop because KDE's wallpaper can't take a filter. Loaded through a Loader: without
// kdeplasma-addons this file just fails to load.
import QtQuick
import org.kde.plasma.wallpapers.potd

Item {
    id: bv
    property string provider: "bing"
    PotdBackend {
        id: backend
        identifier: bv.provider
        arguments: bv.provider !== "bing" ? []
            : bv.height > bv.width ? [1080, 1920]
            : (bv.width * Screen.devicePixelRatio > 1920 ? [3840, 2160] : [1920, 1080])
    }
    CrossfadeImage {
        anchors.fill: parent
        fadeDuration: 800
        source: backend.localUrl ? (String(backend.localUrl).startsWith("file:") ? backend.localUrl : "file://" + backend.localUrl) : ""
    }
}
