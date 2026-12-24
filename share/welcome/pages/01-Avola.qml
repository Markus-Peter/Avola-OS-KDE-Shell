// "Welcome to Avola" tour (Markus 2026-12-24), page 1 – shown by KDE's Welcome Center: plasma-welcome --pages …
// Read docs/welcome-tour.md. Every page stands alone: any other file in KDE's extra-pages folder would become a page.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: i18nd("avola-shell", "Welcome to Avola OS")
    // the tagline's initials in the accent colour, as in the apps; name and tagline are never translated
    readonly property string tagline: "A Vault Of Lovely Apps".split(" ").map(w => w[0] === w[0].toLowerCase() ? w
        : "<font color='" + Kirigami.Theme.highlightColor + "'><b>" + w[0] + "</b></font>" + w.slice(1)).join(" ")
    description: tagline + "<br><br>" + i18nd("avola-shell", "Avola wants to be a system you simply use: calm, hard to break, and with good apps close at hand – for everyday work, for developers and for local AI. This short tour shows what we add.")
        + "<br><br>" + i18nd("avola-shell", "Avola is built on Fedora and KDE. Their own tools and settings are all here and work the way you know them. Thank you to both communities!")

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
                source: "file:///usr/share/avola/welcome/images/avola-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }
    }
}
