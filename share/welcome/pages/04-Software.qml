// "Welcome to Avola" tour (Markus 2026-12-24), page 4 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: i18nd("avola-shell", "Many ways to install apps")
    description: i18nd("avola-shell", "PTLA is the easy way, but not the only one. KDE's Discover offers all the apps of Flathub as Flatpaks. Gear Lever puts AppImages into your app menu and updates them. And Homebrew, which you add in PTLA, brings tools for the terminal.")
        + "<br><br>" + i18nd("avola-shell", "All of them stay separate from the system part: an app can hardly break it, and a system update leaves your apps alone.")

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
                source: "file:///usr/share/avola/welcome/images/software-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            text: i18nd("avola-shell", "Open Discover")
            icon.name: "plasmadiscover"
            onClicked: Welcome.Utils.launchApp("org.kde.discover")
        }
    }
}
