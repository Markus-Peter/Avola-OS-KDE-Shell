// Settings → Background → Own folder: the folder of pictures for the desktop.
import QtQuick
import QtQuick.Dialogs

FolderDialog {
    signal chosen(string path)
    title: "Folder with your wallpapers"
    onAccepted: chosen(decodeURIComponent(String(selectedFolder).replace(/^file:\/\//, "")))
}
