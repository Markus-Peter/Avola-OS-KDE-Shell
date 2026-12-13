// Power buttons in the card's header: log out, restart, shut down – at once,
// through gladsheim-power (no waiting for every window to close, see there).
// One click arms a button (filled, "Click again to …"), a second click within
// 4 s does it – so a stray click can't end the session.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: power
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing

    property string armed: ""            // logout | reboot | off
    property string error: ""
    property var hoveredButton: null

    readonly property var names: ({ "logout": "Log out", "reboot": "Restart", "off": "Shut down" })

    Timer {
        id: disarm
        interval: 4000
        onTriggered: power.armed = ""
    }
    Connections {
        target: power.card
        function onRefresh() { power.armed = ""; power.error = ""; }
    }

    function press(action) {
        error = "";
        if (armed !== action) {
            armed = action;
            disarm.restart();
            return;
        }
        disarm.stop();
        armed = "";
        app.exec.run("gladsheim-power " + action, (code, out, err) => {
            if (code !== 0) power.error = (err || out).trim().split("\n").pop();
        });
    }

    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: Kirigami.Units.smallSpacing * 2

        Repeater {
            model: ["logout", "reboot", "off"]
            RoundToggle {
                required property string modelData
                implicitWidth: Kirigami.Units.gridUnit * 2.2
                glyph: modelData === "off" ? "power" : (modelData === "reboot" ? "restart" : "logout")
                label: power.names[modelData]
                checked: power.armed === modelData
                onHoveredChanged: {
                    if (hovered) power.hoveredButton = modelData;
                    else if (power.hoveredButton === modelData) power.hoveredButton = null;
                }
                onClicked: power.press(modelData)
            }
        }
    }

    PlasmaComponents.Label {
        Layout.alignment: Qt.AlignRight
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        opacity: power.error ? 1 : 0.75
        color: power.error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
        text: power.error ? power.error
            : power.armed ? "Click again to " + power.names[power.armed].toLowerCase()
            : power.hoveredButton ? power.names[power.hoveredButton]
            : " "
    }
}
