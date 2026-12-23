// First download: pick or create the folder (in the home folder) where all themes go.
import QtQuick
import QtQuick.Dialogs

FolderDialog {
    signal chosen(string path)
    title: i18n("Where should downloaded themes go? (a folder in your home folder)")
    onAccepted: chosen(decodeURIComponent(String(selectedFolder).replace(/^file:\/\//, "")))
}
