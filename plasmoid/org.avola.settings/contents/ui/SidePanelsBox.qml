// Side panels (Markus 2026-12-21): four small KDE panels at the screen sides – left upper, left lower,
// right upper, right lower. Version 1 (a card per panel) with version 2's mini screen on the left,
// which redraws itself from the state (which panels are on, their apps, floating or on the edge).
// Everything runs `avola-sidepanels …` (KDE's own panels + Quick launch; see the command's help).
// A panel can hold PLUG's dock strip instead of apps (Markus 2026-12-23) – offered while PLUG is installed.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

GridLayout {
    id: sp
    // narrow (a column of the detached window): the mini screen above the cards
    columns: width < Kirigami.Units.gridUnit * 28 ? 1 : 2
    property var panel
    property var st: ({ on: false, panels: [] })
    property int picking: 0                    // the panel the app picker adds to
    property var allApps: []
    Layout.fillWidth: true
    columnSpacing: Kirigami.Units.largeSpacing
    rowSpacing: Kirigami.Units.smallSpacing

    function refresh() {
        panel.app.exec.run("avola-sidepanels status", (code, out) => {
            try { sp.st = JSON.parse(out); } catch (e) {}
        });
    }
    function run(args) { panel.act("avola-sidepanels " + args); }
    function pn(n) { return (st.panels || [])[n - 1] || {}; }
    function shown(n) { return !!st.on && !!pn(n).on; }
    function isPlug(n) { return !!st.plug && pn(n).content === "plug"; }

    // ---- the mini screen (left) ------------------------------------------------------------
    Item {
        id: mini
        Layout.alignment: Qt.AlignTop
        Layout.preferredWidth: Kirigami.Units.gridUnit * 13
        Layout.preferredHeight: Math.round(Layout.preferredWidth * 0.625)
        readonly property real sw: width
        readonly property real sh: height
        readonly property color ink: Kirigami.Theme.textColor
        readonly property color acc: Kirigami.Theme.highlightColor
        Rectangle {                                // the screen
            anchors.fill: parent
            radius: Kirigami.Units.cornerRadius
            color: Qt.rgba(0, 0, 0, 0.28)
            border.width: 1
            border.color: Qt.rgba(mini.ink.r, mini.ink.g, mini.ink.b, 0.18)
        }
        Rectangle {                                // the top bar (or the slim bar of the bottom layout)
            x: 5; y: 4; width: mini.sw - 10; height: Math.max(4, mini.sh * 0.05); radius: height / 2
            color: Qt.rgba(mini.ink.r, mini.ink.g, mini.ink.b, 0.22)
        }
        Rectangle {                                // the dock, or the bottom panel
            readonly property bool full: sp.panel.layoutName === "bottom"
            width: full ? mini.sw - 10 : mini.sw * 0.32
            height: Math.max(4, mini.sh * 0.06); radius: height / 2
            x: (mini.sw - width) / 2; y: mini.sh - height - 4
            color: Qt.rgba(mini.ink.r, mini.ink.g, mini.ink.b, 0.22)
        }
        Repeater {
            model: 4
            Item {
                id: mp
                required property int index
                readonly property int n: index + 1
                readonly property var p: sp.pn(n)
                readonly property bool onRight: n > 2
                readonly property bool lower: n % 2 === 0
                readonly property bool on: sp.shown(n)
                readonly property real thick: Math.max(9, mini.sw * 0.065)
                readonly property real step: thick * 0.95
                readonly property int count: (p.apps || []).length
                readonly property bool plug: sp.isPlug(n)
                readonly property real len: plug ? mini.sh * 0.42 - thick
                                          : Math.min(mini.sh * 0.42, Math.max(thick * 1.6, count * step + thick * 0.5))
                readonly property real gap: p.position === "attach" ? 0 : 3
                width: thick; height: len
                x: onRight ? mini.sw - thick - gap : gap
                // like avola-sidepanels (Markus 2026-12-23): upper ones start 80 px under the top bar,
                // lower ones 80 px under the middle of the screen (80 px ≈ 5 % of a 1728 px screen)
                y: lower ? mini.sh * 0.55 : 4 + Math.max(4, mini.sh * 0.05) + mini.sh * 0.05
                Rectangle {
                    anchors.fill: parent
                    radius: mp.p.position === "attach" ? 2 : width / 2
                    color: mp.on ? Qt.rgba(mini.acc.r, mini.acc.g, mini.acc.b, mp.p.show === "hidden" ? 0.12 : 0.3) : "transparent"
                    border.width: 1
                    border.color: mp.on ? mini.acc : Qt.rgba(mini.ink.r, mini.ink.g, mini.ink.b, 0.25)
                    opacity: mp.on ? 1 : 0.7
                }
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: mp.thick * 0.25
                    spacing: mp.step - mp.thick * 0.7
                    visible: mp.on && !mp.plug
                    Repeater {
                        model: mp.p.apps || []
                        Kirigami.Icon {
                            required property var modelData
                            required property int index
                            visible: (index + 1) * mp.step < mp.len
                            source: modelData.icon
                            width: mp.thick * 0.7; height: width
                        }
                    }
                }
                PlasmaComponents.Label {                 // PLUG's strip: its name along the panel
                    visible: mp.on && mp.plug
                    anchors.centerIn: parent
                    rotation: -90
                    text: "PLUG"
                    color: mini.acc
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.75
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1
                }
                PlasmaComponents.Label {
                    text: mp.p.name || ""
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.85
                    opacity: mp.on ? 0.9 : 0.45
                    anchors.verticalCenter: parent.verticalCenter
                    x: mp.onRight ? -implicitWidth - 3 : mp.thick + 3
                }
                TapHandler { onTapped: if (sp.panel.isFolded("side" + mp.n)) sp.panel.toggleFold("side" + mp.n) }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
        }
    }

    // ---- the four cards (right): left edge | right edge, as on the screen ----------------------
    GridLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        id: cards
        // the menu in one column (Markus 2026-12-24): the cards below each other, 1 to 4
        readonly property bool wide: sp.width > Kirigami.Units.gridUnit * 38
        columns: wide ? 2 : 1
        columnSpacing: Kirigami.Units.smallSpacing
        rowSpacing: Kirigami.Units.smallSpacing
        Repeater {
            model: cards.wide ? [1, 3, 2, 4] : [1, 2, 3, 4]      // wide: upper pair, lower pair
            Rectangle {
                id: card
                required property int modelData
                readonly property int n: modelData
                readonly property var p: sp.pn(n)
                readonly property bool folded: sp.panel.isFolded("side" + n)
                property bool editing: false
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: 1
                implicitHeight: cc.implicitHeight + Kirigami.Units.smallSpacing * 2
                radius: Kirigami.Units.cornerRadius
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14)
                ColumnLayout {
                    id: cc
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        PlasmaComponents.Switch {
                            checked: !!card.p.on
                            enabled: !sp.panel.busy
                            onToggled: sp.run((checked ? "on " : "off ") + card.n)
                        }
                        PlasmaComponents.Label {
                            visible: !card.editing
                            text: card.p.name || i18n("Panel %1", card.n)
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        PlasmaComponents.TextField {
                            id: nameField
                            visible: card.editing
                            Layout.fillWidth: true
                            text: card.p.name || ""
                            maximumLength: 24
                            font: Kirigami.Theme.smallFont
                            onAccepted: { card.editing = false; sp.run("name " + card.n + " " + sp.panel.app.q(text)); }
                            Keys.onEscapePressed: card.editing = false
                        }
                        PlasmaComponents.ToolButton {
                            icon.name: card.editing ? "dialog-ok-apply" : "edit-rename"
                            display: QQC2.AbstractButton.IconOnly
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small * 1.6
                            onClicked: {
                                if (card.editing) nameField.accepted();
                                else { card.editing = true; nameField.forceActiveFocus(); nameField.selectAll(); }
                            }
                            PlasmaComponents.ToolTip { text: card.editing ? i18n("Save the name") : i18n("Rename") }
                        }
                        PlasmaComponents.Label {
                            text: (card.n > 2 ? "right" : "left") + " · " + (card.n % 2 ? "upper" : "lower")
                            font: Kirigami.Theme.smallFont
                            opacity: 0.55
                        }
                        PlasmaComponents.ToolButton {
                            text: card.folded ? "◂" : "▾"
                            onClicked: sp.panel.toggleFold("side" + card.n)
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small * 1.6
                        }
                    }
                    ColumnLayout {
                        visible: !card.folded
                        Layout.fillWidth: true
                        spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)
                        opacity: card.p.on && sp.st.on ? 1 : 0.6
                        Field { label: i18n("Show")
                            Seg {
                                Layout.fillWidth: true
                                options: [["always", i18n("Always")], ["covered", i18n("Hide if covered")], ["hidden", i18n("Hidden")]]
                                value: card.p.show || "covered"
                                enabledAll: !sp.panel.busy
                                onPicked: (v) => sp.run("show " + card.n + " " + v)
                            }
                        }
                        Field { label: i18n("Position")
                            Seg {
                                Layout.fillWidth: true
                                options: [["float", i18n("Floating")], ["attach", i18n("On the edge")]]
                                value: card.p.position || "float"
                                enabledAll: !sp.panel.busy
                                onPicked: (v) => sp.run("position " + card.n + " " + v)
                            }
                        }
                        Field { label: i18n("Size")
                            Sleek {
                                id: sizeSlider
                                Layout.fillWidth: true
                                from: 24; to: 72; step: 2
                                value: card.p.size > 0 ? card.p.size : Math.round(Kirigami.Units.gridUnit * (sp.isPlug(card.n) ? 3.4 : 2.4))
                                onPressedChanged: if (!pressed) sp.run("size " + card.n + " " + v)
                            }
                            PlasmaComponents.Label { text: sizeSlider.v + " px"; font: Kirigami.Theme.smallFont }
                        }
                        Field { label: i18n("Content")
                            visible: !!sp.st.plug || card.p.content === "plug"
                            Seg {
                                Layout.fillWidth: true
                                options: [["apps", i18n("Apps")], ["plug", "PLUG"]]     // the name stays English
                                value: sp.isPlug(card.n) ? "plug" : "apps"
                                enabledAll: !sp.panel.busy
                                onPicked: (v) => sp.run("content " + card.n + " " + v)
                            }
                        }
                        Field { label: i18n("Apps")
                            visible: !sp.isPlug(card.n)
                            Flow {
                                Layout.fillWidth: true
                                spacing: 2
                                Repeater {
                                    model: card.p.apps || []
                                    PlasmaComponents.ToolButton {
                                        required property var modelData
                                        icon.name: modelData.icon
                                        display: QQC2.AbstractButton.IconOnly
                                        implicitWidth: Kirigami.Units.iconSizes.small * 1.7
                                        implicitHeight: implicitWidth
                                        onClicked: sp.run("remove " + card.n + " " + sp.panel.app.q(modelData.id))
                                        PlasmaComponents.ToolTip { text: i18n("%1 – click to remove", modelData.name) }
                                    }
                                }
                                PlasmaComponents.ToolButton {
                                    text: "+"
                                    implicitWidth: Kirigami.Units.iconSizes.small * 1.7
                                    implicitHeight: implicitWidth
                                    enabled: !sp.panel.busy
                                    onClicked: picker.openFor(card.n)
                                    PlasmaComponents.ToolTip { text: i18n("Add an app") }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- the app picker: a search field and the menu's apps ----------------------------------
    QQC2.Popup {
        id: picker
        parent: sp.panel
        width: Math.min(sp.panel.width * 0.6, Kirigami.Units.gridUnit * 18)
        height: Math.min(sp.panel.height * 0.8, Kirigami.Units.gridUnit * 22)
        x: (sp.panel.width - width) / 2
        y: (sp.panel.height - height) / 2
        modal: true
        focus: true
        function openFor(n) {
            sp.picking = n;
            search.text = "";
            if (!sp.allApps.length)
                sp.panel.app.exec.run("avola-sidepanels apps", (c, out) => { try { sp.allApps = JSON.parse(out); } catch (e) {} });
            open();
            search.forceActiveFocus();
        }
        background: Rectangle {
            radius: Kirigami.Units.cornerRadius
            color: Kirigami.Theme.backgroundColor
            border.width: 1
            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.2)
        }
        contentItem: ColumnLayout {
            spacing: Kirigami.Units.smallSpacing
            PlasmaComponents.Label {
                text: i18n("Add an app to %1", sp.pn(sp.picking).name || "")
                font.weight: Font.DemiBold
            }
            PlasmaComponents.TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: i18n("Search")
            }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                QQC2.ScrollBar.vertical: QQC2.ScrollBar { policy: size < 1 ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff }
                readonly property real barW: QQC2.ScrollBar.vertical.visible ? QQC2.ScrollBar.vertical.width : 0
                readonly property var have: (sp.pn(sp.picking).apps || []).map(a => a.id)
                model: sp.allApps.filter(a => list.have.indexOf(a.id) < 0
                                         && (!search.text || a.name.toLowerCase().indexOf(search.text.toLowerCase()) >= 0))
                delegate: PlasmaComponents.ItemDelegate {
                    required property var modelData
                    width: ListView.view.width - ListView.view.barW
                    icon.name: modelData.icon
                    text: modelData.name
                    onClicked: { picker.close(); sp.run("add " + sp.picking + " " + sp.panel.app.q(modelData.id)); }
                }
            }
        }
    }
}
