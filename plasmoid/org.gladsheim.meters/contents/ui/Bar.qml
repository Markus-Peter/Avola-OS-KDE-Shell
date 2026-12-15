// In the bar: [settings] CPU GPU RAM CPU° GPU° DISK NET – a small label over each
// value, all in one pill. Click (anywhere but the settings button) opens the panel.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: bar
    property var app

    Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
    Layout.preferredWidth: Layout.minimumWidth
    Layout.fillHeight: true

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Math.round(parent.height * 0.12)
        anchors.bottomMargin: anchors.topMargin
        radius: height / 2
        color: Kirigami.Theme.highlightColor
        opacity: (hover.hovered || (bar.app && bar.app.expanded)) ? 0.35 : 0.12
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
    HoverHandler { id: hover }
    TapHandler { onTapped: bar.app.expanded = !bar.app.expanded }

    readonly property var values: {
        const a = bar.app;
        a.tick;   // re-evaluate every second
        const v = [
            ["CPU", a.pct(a.num(cpuUsageProxy()))],
            ["RAM", a.pct(a.num(memProxy()))],
            ["CPU °", a.deg(a.cpuTemperature)],
            ["DISK", a.bytes(a.num(diskReadProxy()) + a.num(diskWriteProxy()), true)],
            ["NET", a.bytes(a.num(netDownProxy()) + a.num(netUpProxy()), true)]
        ];
        if (a.hasGpu) {
            v.splice(1, 0, ["GPU", a.pct(a.num(gpuUsageProxy()))]);
            v.splice(4, 0, ["GPU °", a.deg(a.num(gpuTempProxy()))]);
        }
        return v;
    }
    // The sensors live in main.qml; reach them through the app's children by id
    function cpuUsageProxy() { return bar.app.sensor("cpu"); }
    function memProxy() { return bar.app.sensor("mem"); }
    function gpuUsageProxy() { return bar.app.sensor("gpu"); }
    function gpuTempProxy() { return bar.app.sensor("gpuTemp"); }
    function diskReadProxy() { return bar.app.sensor("diskR"); }
    function diskWriteProxy() { return bar.app.sensor("diskW"); }
    function netDownProxy() { return bar.app.sensor("netD"); }
    function netUpProxy() { return bar.app.sensor("netU"); }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.largeSpacing

        PlasmaComponents.ToolButton {
            icon.name: "configure"
            icon.color: Kirigami.Theme.highlightColor
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "System Settings"
            onClicked: bar.app.openSystemSettings()
            PlasmaComponents.ToolTip.text: text
            PlasmaComponents.ToolTip.visible: hovered
        }
        Repeater {
            model: bar.values
            ColumnLayout {
                required property var modelData
                spacing: -2
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: modelData[0]
                    font.pixelSize: Math.max(8, Kirigami.Theme.smallFont.pixelSize * 0.8)
                    opacity: 0.6
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: modelData[1]
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
