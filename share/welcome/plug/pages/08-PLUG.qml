// "Welcome to Avola" tour (Markus 2026-12-24), PLUG's page – shown by KDE's Welcome Center: plasma-welcome --pages …
// Only in images that have PLUG: tools/welcome-plug.sh puts it into the tour. Read docs/welcome-tour.md.
// Text approved by Markus (Linux-Apps, app-plug/docs/welcome-text.md); "unplugged" stays recognisable in every language.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome as Welcome

Welcome.Page {
    id: page
    heading: "PLUG"
    // the tagline's initials in the accent colour, as in the apps; name and tagline are never translated
    readonly property string tagline: "Pause Lovely Uplinks Globally".split(" ").map(w =>
        "<font color='" + Kirigami.Theme.highlightColor + "'><b>" + w[0] + "</b></font>" + w.slice(1)).join(" ")
    description: tagline + "<br><br>" + i18nd("avola-shell", "PLUG shows which apps go online, how much they send and where to.")
        + "<br><br>" + i18nd("avola-shell", "Even rock stars go <b>unplugged</b> sometimes, and the music still plays. Your apps can do the same: one click and an app is <b>unplugged</b>. It stays open, but it can't go online. Two clicks plug it back in.")
        + "<br><br>" + i18nd("avola-shell", "A new app has to ask first, and only the admin password lets it in. PLUG is off until you switch it on, and what it counts stays on your computer. It is not protection against malware, and commands in a terminal count as the terminal.")
        + "<br><br>" + i18nd("avola-shell", "To open it, press Meta (Windows) and type PLUG.")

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
                source: "file:///usr/share/avola/welcome/images/plug-"
                    + (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ? "dark" : "light") + ".svg"
            }
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            text: i18nd("avola-shell", "Open PLUG")
            icon.name: "io.github.markuspeter.Plug"
            onClicked: Welcome.Utils.launchApp("io.github.markuspeter.Plug")
        }
    }
}
