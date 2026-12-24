// The Avola menu in the bar (Markus 2026-12-19):
//   [images] | [log out] [restart] [shut down] | [Avola / settings] | [do not disturb] [lock] [caffeine] [animations] [tiling]
// One thin divider between the four groups; every pill has the same roundness (Settings →
// Panels → Pill roundness), strength (Button strength) and icon size (Button size).
// The colours are switched inside the panel – no ◀ ▶ here, and no widget tooltip.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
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

    // one of the three times in the cup's menu
    component Time: PlasmaExtras.MenuItem {
        property int nr
        readonly property int m: bar.app ? bar.app.caffeineTimes[nr] : 0
        text: !bar.app ? "" : m < 60 ? i18np("%1 minute", "%1 minutes", m)
            : m % 60 ? bar.app.timeText(m) : i18np("%1 hour", "%1 hours", m / 60)
        icon: bar.app && bar.app.caffeine && bar.app.caffeineUntil > 0 && bar.app.caffeineChoice === m ? "checkmark" : ""
        onClicked: bar.app.startCaffeine(m)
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
            tip: i18n("SLIDE – system images")
            sub: !bar.app ? "" : !bar.app.imagesInstalled ? i18n("The Bootc Image Switcher is not installed.")
                : bar.app.imageError ? i18n("Could not check for updates: %1.", bar.app.imageError)
                : bar.app.imageWaiting ? i18n("A newer image starts with the next boot.")
                : bar.app.imageReady ? i18n("A newer image is ready.")
                : i18n("Keep, lock, update or switch the system image.")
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
                     ? ({ logout: i18n("Click again to log out"), reboot: i18n("Click again to restart"),
                          off: i18n("Click again to shut down") })[modelData]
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
                        text: i18n("Avola")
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
            tip: i18n("Lock the screen")
            onClicked: bar.app.exec.run("avola-lock")
        }
        MenuButton {
            id: cup
            app: bar.app
            glyph: bar.app && bar.app.caffeine ? "cup-full" : "cup-empty"
            on: !!bar.app && bar.app.caffeine
            tip: !bar.app || !bar.app.caffeine ? i18n("Caffeine – keep the screen on")
                 : bar.app.caffeineEnds ? i18n("Caffeine on until %1", bar.app.caffeineEnds) : i18n("Caffeine on – the screen stays on")
            sub: i18n("Right click: choose how long")
            onClicked: bar.app.toggleCaffeine()
            // right click: the three times from Avola settings → Desktop → Caffeine (Markus 2026-12-24)
            hasMenu: true
            onMenuAsked: cupMenu.openRelative()
            PlasmaExtras.Menu {
                id: cupMenu
                visualParent: cup
                placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
                Time { nr: 0 }
                Time { nr: 1 }
                Time { nr: 2 }
            }
        }
        // calm: every animation off at once (avola-animations – KDE's animation speed 0.2 (not Instant – the halo),
        // living wallpapers still); Markus 2026-12-21, for the VM
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.calm ? "stand" : "run"
            on: !!bar.app && bar.app.calm
            tip: bar.app && bar.app.calm ? i18n("Animations off – click to turn them back on")
                                         : i18n("Animations on – click to turn them all off (saves CPU)")
            onClicked: bar.app.toggleCalm()
        }
        MenuButton {
            app: bar.app
            glyph: bar.app && bar.app.tiling === "on" ? "tile" : "float"
            on: !!bar.app && bar.app.tiling === "on"
            available: !bar.app || bar.app.tiling !== "missing"
            tip: !bar.app ? "" : bar.app.tiling === "missing" ? i18n("Tiling is not installed")
                 : bar.app.tiling === "on" ? i18n("Tiling on – windows are arranged side by side") : i18n("Tiling off – windows float freely")
            onClicked: bar.app.toggleTiling()
        }
    }
}
