// "Welcome to Avola" tour (Markus 2026-12-24), page 4 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: "SLIDE"
    // the tagline's initials in the accent colour, as in the apps; name and tagline are never translated
    readonly property string tagline: "Switch Lovely Images Directly and Easily".split(" ").map(w => w[0] === w[0].toLowerCase() ? w
        : "<font color='" + Kirigami.Theme.highlightColor + "'><b>" + w[0] + "</b></font>" + w.slice(1)).join(" ")
    description: tagline + "<br><br>" + i18nd("avola-shell", "Your whole system is one image. Update it, keep a version you like, or go back to the one before. Usually this takes commands in a terminal; SLIDE does all of that for you with a few clicks.")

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
                source: "file:///usr/share/avola/welcome/images/slide-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            text: i18nd("avola-shell", "Open SLIDE")
            icon.name: "io.github.markuspeter.BootcImageSwitcher"
            onClicked: Welcome.Utils.launchApp("io.github.markuspeter.BootcImageSwitcher")
        }
    }
}
