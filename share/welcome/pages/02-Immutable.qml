// "Welcome to Avola" tour (Markus 2026-12-24), page 2 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: i18nd("avola-shell", "An immutable system")
    description: i18nd("avola-shell", "Avola is an immutable distro, built on Fedora Atomic: the system part is read-only. That makes it more secure and hard to break by accident, and every update is checked for Avola's signature. If an update causes trouble, you go back to the version before.")
        + "<br><br>" + i18nd("avola-shell", "Your own files are not read-only, and going back to an older version does not bring them back. So take good care of them and make backups – you find apps for that in PTLA.")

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
                source: "file:///usr/share/avola/welcome/images/immutable-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }
    }
}
