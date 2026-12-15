// The test switch's "Install a theme file": KDE's file picker. Loaded only when needed.
import QtQuick
import QtQuick.Dialogs

FileDialog {
    signal chosen(string path)
    title: "Install a theme file (test)"
    nameFilters: ["Gladsheim themes (*.gtheme.tar.gz)"]
    onAccepted: chosen(decodeURIComponent(String(selectedFile).replace(/^file:\/\//, "")))
}
