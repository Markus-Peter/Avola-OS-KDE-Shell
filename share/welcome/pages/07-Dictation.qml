// "Welcome to Avola" tour (Markus 2026-12-24), page 7 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: i18nd("avola-shell", "Speak instead of typing")
    description: i18nd("avola-shell", "Press Meta (Windows) + A and talk. Press Meta+A again, and your words appear where the cursor is. That is ideal for brainstorming, notes and long messages.")
        + "<br><br>" + i18nd("avola-shell", "It works fully offline: no account, no cloud, and your voice never leaves this computer. Dictation can hardly be more private. Only the first time, the speech model is downloaded (about 740 MB).")

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Image {      // drawn 2:1 by tools/make-welcome-pictures.py, one for dark and one for light windows
                anchors.centerIn: parent
                width: Math.round(Math.min(parent.width, parent.height * 2, Kirigami.Units.gridUnit * 40))
                height: Math.round(width / 2)
                sourceSize: Qt.size(width, height)
                fillMode: Image.PreserveAspectFit
                source: "file:///usr/share/avola/welcome/images/dictation-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }
    }
}
