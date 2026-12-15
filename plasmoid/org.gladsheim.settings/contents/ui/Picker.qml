// "Own picture": Qt's file dialog – on Plasma that is KDE's own file picker
// (through the desktop portal). Loaded only when needed, so a missing
// QtQuick.Dialogs can't break the panel.
import QtQuick
import QtQuick.Dialogs

FileDialog {
    id: dlg
    signal chosen(string path)
    title: "Choose a picture for the background"
    nameFilters: ["Pictures (*.jpg *.jpeg *.png *.webp *.avif *.svg)"]
    onAccepted: chosen(String(selectedFile).replace(/^file:\/\//, ""))
}
