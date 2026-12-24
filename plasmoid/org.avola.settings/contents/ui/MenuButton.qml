// One button of the Avola menu: a square pill (roundness = Settings → Panels → Pill roundness,
// strength = Button strength, icon = Button size), Avola's own line glyph in the colour
// chosen under Colours in the bar (text, accent or partner), Plasma's own tooltip below the bar. "on" fills the pill (caffeine, tiling, Do not
// disturb), "armed" turns it to the warning colour (a power button waiting for its 2nd click).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

Item {
    id: mb
    property var app
    property string glyph
    property string tip
    property string sub: ""
    property bool on: false
    property bool armed: false
    property bool available: true
    property bool dot: false
    signal clicked()
    property bool hasMenu: false           // a right click emits menuAsked() instead of opening Plasma's own menu
    signal menuAsked()

    Layout.fillHeight: true
    Layout.preferredWidth: height
    Layout.minimumWidth: Kirigami.Units.iconSizes.medium

    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: parent.height * 0.86
        height: width
        radius: height / 2 * (mb.app ? mb.app.pillRound : 1)
        color: mb.armed ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.highlightColor
        opacity: !mb.app ? 0 : mb.armed ? 0.55
               : mb.on ? Math.min(1, mb.app.pillOpacity + 0.33)
               : (mouse.containsMouse ? Math.min(1, mb.app.pillOpacity + 0.23) : 0)
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
    Glyph {
        anchors.centerIn: parent
        width: Math.max(mb.height * (mb.app ? mb.app.iconScale : 0.7), Kirigami.Units.iconSizes.small)
        height: width
        name: mb.glyph
        // Colours in the bar: text colour, accent or partner (avola-partner)
        color: mb.app ? mb.app.buttonColour : Kirigami.Theme.textColor
        opacity: mb.available ? 1 : 0.4
    }
    // the dot (a newer image is ready): the desktop's highlight colour, never hard-coded
    Rectangle {
        visible: mb.dot
        width: Math.round(mb.height * 0.26)
        height: width
        radius: width / 2
        anchors.right: pill.right
        anchors.top: pill.top
        color: Kirigami.Theme.highlightColor
        border.width: 1
        border.color: Kirigami.Theme.backgroundColor
    }
    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        mainText: mb.tip
        subText: mb.sub
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: mb.hasMenu ? Qt.LeftButton | Qt.RightButton : Qt.LeftButton
            onClicked: (e) => { if (e.button === Qt.RightButton) mb.menuAsked(); else mb.clicked(); }
        }
    }
}
