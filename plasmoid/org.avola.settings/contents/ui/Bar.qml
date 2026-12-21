// The Avola menu in the bar (Markus 2026-12-19):
//   [images] | [log out] [restart] [shut down] | [Avola / settings] | [do not disturb] [lock] [caffeine] [animations] [tiling]
// One thin divider between the four groups; every pill has the same roundness (Settings →
// Panels → Pill roundness), strength (Button strength) and icon size (Button size).
// The colours are switched inside the panel – no ◀ ▶ here, and no widget tooltip.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: bar
    property var app

    Layout.minimumWidth: row.implicitWidth + Kirigami.Units.smallSpacing
    Layout.preferredWidth: Layout.minimumWidth
    Layout.fillHeight: true

    component Divider: Rectangle {
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: Kirigami.Units.smallSpacing
        Layout.rightMargin: Kirigami.Units.smallSpacing
        implicitWidth: 1
        implicitHeight: Math.round(bar.height * 0.5)
        color: Kirigami.Theme.textColor
        opacity: 0.25
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 0

        // 1 · System images (Bootc Image Switcher); a dot when a newer image is ready
        MenuButton {
            app: bar.app
            glyph: "images"
            available: !bar.app || bar.app.imagesInstalled
            dot: !!bar.app && bar.app.imagesInstalled && (bar.app.imageReady || bar.app.imageWaiting)
            tip: "System images"
            sub: !bar.app ? "" : !bar.app.imagesInstalled ? "The Bootc Image Switcher is not installed."
                : bar.app.imageError ? "Could not check for updates: " + bar.app.imageError + "."
                : bar.app.imageWaiting ? "A newer image starts with the next boot."
                : bar.app.imageReady ? "A newer image is ready."
                : "Keep, lock, update or switch the system image."
            onClicked: bar.app.openImages()
        }
        Divider {}

        // 2 · Log out, restart, shut down – one click arms, a second click within 4 s does it
        Repeater {
            model: ["logout", "reboot", "off"]
            MenuButton {
                required property string modelData
                app: bar.app
                glyph: modelData === "off" ? "power" : (modelData === "reboot" ? "restart" : "logout")
                armed: !!bar.app && bar.app.armed === modelData
                tip: !bar.app ? "" : bar.app.armed === modelData
                     ? "Click again to " + bar.app.powerNames[modelData].toLowerCase()
                     : bar.app.powerNames[modelData]
                sub: bar.app && bar.app.powerError ? bar.app.powerError : ""
                onClicked: bar.app.press(modelData)
            }
        }
        Divider {}

        // 3 · Avola settings – two lines keep the button slim
        Item {
            id: settingsButton
            readonly property bool lit: mouse.containsMouse || (bar.app && bar.app.expanded)
            Layout.fillHeight: true
            Layout.preferredWidth: content.implicitWidth + Kirigami.Units.largeSpacing * 2
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: Math.round(parent.height * 0.07)
                anchors.bottomMargin: anchors.topMargin
                radius: height / 2 * (bar.app ? bar.app.pillRound : 1)
                color: Kirigami.Theme.highlightColor
                opacity: !bar.app ? 0.12 : (settingsButton.lit ? Math.min(1, bar.app.pillOpacity + 0.23)
                                                                : bar.app.pillOpacity)
                Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
            }
            RowLayout {
                id: content
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing
                Glyph {
                    Layout.preferredWidth: Math.max(bar.height * (bar.app ? bar.app.iconScale : 0.7) * 0.85, Kirigami.Units.iconSizes.small)
                    Layout.preferredHeight: Layout.preferredWidth
                    name: "sliders"
                    color: bar.app ? bar.app.buttonColour : Kirigami.Theme.textColor
                }
                ColumnLayout {
                    spacing: 0
                    PlasmaComponents.Label {
                        text: "Avola"
                        font.pixelSize: Math.max(9, Math.round(bar.height * 0.30))
                        font.weight: Font.DemiBold
                        color: Kirigami.Theme.highlightColor
                        lineHeight: 0.9
                    }
                    PlasmaComponents.Label {
                        text: "settings"
                        color: bar.app ? bar.app.buttonColour : Kirigami.Theme.textColor
                        font.pixelSize: Math.max(9, Math.round(bar.height * 0.30))
                        lineHeight: 0.9
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: bar.app.expanded = !bar.app.expanded
            }
        }
        Divider {}

        // 4 · Do not disturb (KDE's own), caffeine, animations, tiling
        DndButton { app: bar.app }
        // lock: KDE's own screen lock; caffeine is paused while locked and comes back after
        // (avola-lock) – Markus 2026-12-21
        MenuButton {
            app: bar.app
            glyph: "lock"
            tip: "Lock the screen"
            onClicked: bar.app.exec.run("avola-lock")
        }
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.caffeine ? "cup-full" : "cup-empty"
            on: !!bar.app && bar.app.caffeine
            tip: bar.app && bar.app.caffeine ? "Caffeine on – the screen stays on" : "Caffeine – keep the screen on"
            onClicked: bar.app.toggleCaffeine()
        }
        // calm: every animation off at once (avola-animations – KDE's animation speed "Instant",
        // living wallpapers still); Markus 2026-12-21, for the VM
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.calm ? "stand" : "run"
            on: !!bar.app && bar.app.calm
            tip: bar.app && bar.app.calm ? "Animations off – click to turn them back on"
                                         : "Animations on – click to turn them all off (saves CPU)"
            onClicked: bar.app.toggleCalm()
        }
        // bar and dock on the screen edge or floating (KDE's panel setting "Floating"); Markus 2026-12-21
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.attached ? "bars-attach" : "bars-float"
            on: !!bar.app && bar.app.attached
            tip: bar.app && bar.app.attached ? "Bars on the screen edge – click to let them float"
                                             : "Bars floating – click to put them on the screen edge (more room)"
            onClicked: bar.app.toggleEdge()
        }
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.tiling === "on" ? "tile" : "float"
            on: !!bar.app && bar.app.tiling === "on"
            available: !bar.app || bar.app.tiling !== "missing"
            tip: !bar.app ? "" : bar.app.tiling === "missing" ? "Tiling is not installed"
                 : bar.app.tiling === "on" ? "Tiling on – windows are arranged side by side" : "Tiling off – windows float freely"
            onClicked: bar.app.toggleTiling()
        }
    }
}
