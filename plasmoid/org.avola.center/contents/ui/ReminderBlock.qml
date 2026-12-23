// Small reminder: "in 25 min: text" → a notification that stays until
// clicked away. Runs through avola-remind (a user timer), so it fires even
// if the panel restarts – but not after a reboot or logout.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: reminder
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing * 2

    property var pending: []        // [{id, due, left, text}]

    function refresh() {
        app.exec.run("avola-remind list", (code, out) => {
            const list = [];
            out.split("\n").forEach(line => {
                const f = line.split("\t");
                if (f.length >= 4) list.push({ id: f[0], due: f[1], left: f[2], text: f.slice(3).join(" ") });
            });
            reminder.pending = list;
        });
    }
    Component.onCompleted: refresh()
    Connections {
        target: reminder.card
        function onRefresh() { reminder.refresh(); }
    }
    // Keep "in N min" fresh while the card is open
    Timer {
        interval: 30000; repeat: true
        running: reminder.app && reminder.app.expanded && reminder.pending.length > 0
        onTriggered: reminder.refresh()
    }

    function start() {
        const mins = minutes.value;
        const text = what.text.trim() || i18n("Time is up");
        app.exec.run("avola-remind " + mins + " " + app.q(text), () => reminder.refresh());
        what.text = "";
        what.focus = false;
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Label { text: i18nc("Reminder: In [25] min", "In") }
        PlasmaComponents.SpinBox {
            id: minutes
            from: 1
            to: 600
            value: 25
            editable: true
        }
        PlasmaComponents.Label { text: i18nc("Reminder: In [25] min", "min") }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.TextField {
            id: what
            Layout.fillWidth: true
            placeholderText: i18n("Remind me to…")
            onAccepted: reminder.start()
            // Don't let the card close while typing
            onActiveFocusChanged: if (reminder.app) reminder.app.keepOpen = activeFocus
        }
        PlasmaComponents.Button {
            icon.name: "chronometer-start"
            text: i18n("Start")
            onClicked: reminder.start()
        }
    }

    // Pending reminders
    Repeater {
        model: reminder.pending
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: "appointment-soon"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            PlasmaComponents.Label {
                text: modelData.due + "  " + modelData.text
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            PlasmaComponents.Label {
                text: i18n("in %1 min", modelData.left)
                opacity: 0.7
            }
            PlasmaComponents.ToolButton {
                icon.name: "edit-delete-remove"
                onClicked: reminder.app.exec.run("avola-remind cancel " + reminder.app.q(modelData.id),
                                                 () => reminder.refresh())
            }
        }
    }

    Item { Layout.fillHeight: true }
}
