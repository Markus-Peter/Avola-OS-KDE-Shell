// Loads a block that needs an extra Plasma module (calendar, media, sensors).
// If that module is missing or has changed, a short note shows instead and
// the rest of the card keeps working; the error is in the journal
// (journalctl --user -b | grep -i avola).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

Loader {
    id: block
    property var app
    property var card
    property string file
    property string what

    Layout.fillWidth: true
    Layout.fillHeight: true

    Component.onCompleted: setSource(file, { app: block.app, card: block.card })

    onStatusChanged: {
        if (status === Loader.Error) {
            console.warn("Avola Center: " + what + " (" + file + ") could not be loaded");
            sourceComponent = failed;
        }
    }

    Component {
        id: failed
        PlasmaComponents.Label {
            text: i18n("%1 not available", block.what)
            opacity: 0.6
            wrapMode: Text.Wrap
        }
    }
}
