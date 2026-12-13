/*
 * Gladsheim start-up splash – shown by ksplashqml between the login screen and
 * the desktop (instead of KDE's Breeze splash). The Yggdrasil logo in the
 * theme's accent colour on its background colour – the same look as the boot
 * splash and the login screen. Colours come from the user's colour scheme
 * (gladsheim-theme sets it), so the splash follows the active theme.
 *
 * ksplashqml sets `stage` as Plasma starts (1 … 6); the logo fades in at stage
 * 2, breathes gently while Plasma loads and fades out at stage 5.
 * Try it: ksplashqml org.gladsheim.splash --test
 */
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: Kirigami.Theme.backgroundColor

    property int stage

    onStageChanged: {
        if (stage === 2) {
            fadeIn.start();
        } else if (stage === 5) {
            breathe.stop();
            fadeOut.start();
        }
    }

    Kirigami.Icon {
        id: logo
        anchors.centerIn: parent
        width: Math.round(Math.min(root.width, root.height) * 0.22)
        height: width
        source: Qt.resolvedUrl("file:///usr/share/gladsheim/branding/gladsheim-logo-yggdrasil.svg")
        fallback: "gladsheim-logo"
        isMask: true
        color: Kirigami.Theme.highlightColor
        opacity: 0
    }

    NumberAnimation {
        id: fadeIn
        target: logo
        property: "opacity"
        from: 0
        to: 1
        duration: 600
        easing.type: Easing.OutCubic
        onFinished: breathe.start()
    }

    SequentialAnimation {
        id: breathe
        loops: Animation.Infinite
        NumberAnimation { target: logo; property: "opacity"; to: 0.55; duration: 1100; easing.type: Easing.InOutSine }
        NumberAnimation { target: logo; property: "opacity"; to: 1; duration: 1100; easing.type: Easing.InOutSine }
    }

    NumberAnimation {
        id: fadeOut
        target: logo
        property: "opacity"
        to: 0
        duration: 400
        easing.type: Easing.InCubic
    }
}
