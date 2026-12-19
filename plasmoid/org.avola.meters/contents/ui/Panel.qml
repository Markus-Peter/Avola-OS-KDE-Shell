// The opened panel: one card per resource (CPU, GPU, memory, disk, network),
// each with two minutes of history. Values: KDE's sensor service.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: panel
    property var app
    readonly property real gu: Kirigami.Units.gridUnit

    Layout.minimumWidth: gu * 30
    Layout.preferredWidth: gu * 44
    Layout.minimumHeight: gu * 20
    Layout.preferredHeight: Math.min(col.implicitHeight + gu * 2, gu * 44)

    // Card texts, refreshed with the history every second
    readonly property var a: app
    function s(k) { return a.num(a.sensor(k)); }

    QQC2.ScrollView {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        contentWidth: availableWidth

        ColumnLayout {
            id: col
            width: parent.width
            spacing: Kirigami.Units.largeSpacing

            Card {
                app: panel.a
                title: "CPU"
                device: panel.a.cpuName
                series: { panel.a.tick; return [panel.a.hist.cpu]; }
                max: 100
                pills: {
                    panel.a.tick;
                    const p = [["Usage", panel.a.pct(panel.s("cpu"))]];
                    const f = panel.s("cpuFreq");
                    if (!isNaN(f) && f > 0) p.push(["Clock", (f >= 1000 ? (f / 1000).toFixed(2) + " GHz" : Math.round(f) + " MHz")]);
                    p.push(["Temp", panel.a.deg(panel.a.cpuTemperature)]);
                    return p;
                }
            }
            Card {
                visible: panel.a.hasGpu
                app: panel.a
                title: "GPU"
                device: panel.a.gpuName
                series: { panel.a.tick; return [panel.a.hist.gpu]; }
                max: 100
                pills: {
                    panel.a.tick;
                    const p = [["Usage", panel.a.pct(panel.s("gpu"))], ["Temp", panel.a.deg(panel.s("gpuTemp"))]];
                    const u = panel.s("gpuVram"), t = panel.s("gpuVramT");
                    if (!isNaN(u) && !isNaN(t) && t > 0) p.push(["VRAM", panel.a.bytes(u) + " / " + panel.a.bytes(t)]);
                    return p;
                }
            }
            Card {
                app: panel.a
                title: "Memory"
                device: ""
                series: { panel.a.tick; return [panel.a.hist.mem]; }
                max: 100
                pills: {
                    panel.a.tick;
                    return [["Used", panel.a.pct(panel.s("mem"))],
                            ["", panel.a.bytes(panel.s("memUsed")) + " / " + panel.a.bytes(panel.s("memTotal"))]];
                }
            }
            Card {
                app: panel.a
                title: "Disk"
                device: panel.a.diskName
                series: { panel.a.tick; return [panel.a.hist.diskR, panel.a.hist.diskW]; }
                pills: {
                    panel.a.tick;
                    return [["Read", panel.a.bytes(panel.s("diskR"), true)],
                            ["Write", panel.a.bytes(panel.s("diskW"), true)],
                            ["Full", panel.a.pct(panel.s("diskPct"))]];
                }
            }
            Card {
                app: panel.a
                title: "Network"
                device: panel.a.netName
                series: { panel.a.tick; return [panel.a.hist.netD, panel.a.hist.netU]; }
                pills: {
                    panel.a.tick;
                    return [["Down", panel.a.bytes(panel.s("netD"), true)], ["Up", panel.a.bytes(panel.s("netU"), true)]];
                }
            }
        }
    }
}
