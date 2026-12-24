// "Welcome to Avola" tour (Markus 2026-12-24), page 6 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: i18nd("avola-shell", "Avola DX: for developers and gamers")
    description: i18nd("avola-shell", "The DX edition brings a complete development environment: Docker, Podman and Distrobox for containers, virtual machines with virt-manager, compilers, debuggers, Git tools and much more, ready to use.")
        + "<br><br>" + i18nd("avola-shell", "Games are covered too: Steam is included, with GameMode, MangoHud and Gamescope. If there is a DX image for your computer, you switch to it in SLIDE, and your own files stay where they are.")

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
                source: "file:///usr/share/avola/welcome/images/dx-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }
    }
}
