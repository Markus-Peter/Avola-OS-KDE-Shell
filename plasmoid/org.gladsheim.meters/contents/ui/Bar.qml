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
        radius: height / 2 * (bar.app ? bar.app.pillRound : 1)
        color: Kirigami.Theme.highlightColor
        opacity: !bar.app ? 0.12 : ((hover.hovered || bar.app.expanded)
                 ? Math.min(1, bar.app.pillOpacity + 0.23) : bar.app.pillOpacity)
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
    HoverHandler { id: hover }
    TapHandler { onTapped: bar.app.expanded = !bar.app.expanded }

    readonly property var values: {
        const a = bar.app;
        a.tick;   // re-evaluate every second
        // [label, value, widest value this column can show – it fixes the column's width]
        const v = [
            ["CPU", a.pct(a.num(cpuUsageProxy())), bar.widestPct],
            ["RAM", a.pct(a.num(memProxy())), bar.widestPct],
            ["CPU °", a.deg(a.cpuTemperature), bar.widestDeg],
            ["DISK", a.bytes(a.num(diskReadProxy()) + a.num(diskWriteProxy()), true), bar.widestRate],
            ["NET", a.bytes(a.num(netDownProxy()) + a.num(netUpProxy()), true), bar.widestRate]
        ];
        if (a.hasGpu) {
            v.splice(1, 0, ["GPU", a.pct(a.num(gpuUsageProxy())), bar.widestPct]);
            v.splice(4, 0, ["GPU °", a.deg(a.num(gpuTempProxy())), bar.widestDeg]);
        }
        return v;
    }
    // Fixed widths (Markus 2026-12-16): the pill must not grow and shrink – and so move the
    // whole bar – as the numbers change (NET 12 KB/s → 1.4 MB/s). Each column is as wide as
    // the widest text it can show; bytes() gives at most 3 significant digits + unit.
    readonly property string widestPct: "100%"
    readonly property string widestDeg: "100°"
    readonly property string widestRate: "88.8 MB/s"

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
            icon.width: bar.app ? Math.round(bar.height * bar.app.iconScale) : Kirigami.Units.iconSizes.small
            icon.height: icon.width
            icon.color: Kirigami.Theme.highlightColor
            display: PlasmaComponents.AbstractButton.IconOnly
            text: "System Settings"
            onClicked: bar.app.openSystemSettings()
            // no Qt ToolTip here: in the bar it covers the button (Markus 2026-12-17)
        }
        // A count, not the array: the columns stay, only their texts change each second
        Repeater {
            model: bar.values.length
            ColumnLayout {
                id: col
                required property int index
                readonly property var entry: bar.values[index] || ["", "", ""]
                spacing: -2
                Layout.preferredWidth: Math.ceil(Math.max(nameText.implicitWidth, widest.advanceWidth))
                Layout.minimumWidth: Layout.preferredWidth
                Layout.maximumWidth: Layout.preferredWidth
                TextMetrics { id: widest; font: valueText.font; text: col.entry[2] }
                PlasmaComponents.Label {
                    id: nameText
                    Layout.alignment: Qt.AlignHCenter
                    text: col.entry[0]
                    font.pixelSize: Math.max(8, Kirigami.Theme.smallFont.pixelSize * 0.8)
                    opacity: 0.6
                }
                PlasmaComponents.Label {
                    id: valueText
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: col.entry[1]
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
