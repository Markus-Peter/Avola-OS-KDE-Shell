// Pulse – the opened panel (Markus 2026-12-22): compact cards in the theme's colours – CPU, memory, disk,
// network, every GPU KDE's sensor service finds (gpu0 … gpu3: the ROG's second GPU appears by
// itself), the battery when there is one. Two columns, three when the panel is pulled wider; more
// cards just add rows, and a row that isn't full shares the whole width. The CPU card folds out a list of every core (counted from 1), the card then
// spans the whole width. The pin keeps the panel open. Values: KDE's sensor service.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: panel
    property var app
    readonly property real gu: Kirigami.Units.gridUnit
    readonly property var a: app

    Layout.minimumWidth: gu * 24
    Layout.preferredWidth: gu * 36            // 36 (was 32, Markus 2026-12-23): the tagline fits beside the buttons
    Layout.minimumHeight: gu * 16
    Layout.preferredHeight: Math.min(head.implicitHeight + grid.implicitHeight + gu * 2, gu * 48)

    function s(k) { return a.num(a.sensor(k)); }
    function ghz(mhz) { return isNaN(mhz) || mhz <= 0 ? "" : (mhz >= 1000 ? (mhz / 1000).toFixed(2) + " GHz" : Math.round(mhz) + " MHz"); }
    // lspci's long names: the part in the last brackets ("Radeon 880M / 890M", "GeForce RTX 5090 Laptop GPU")
    function short(n) { const m = n.match(/\[([^\]]+)\][^\[]*$/); return m ? m[1] : n; }
    function topNote(k, fmt) { const t = a.topApps[k]; return t ? t.name + "  " + fmt(t.v) : ""; }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing

        // the top row (Markus 2026-12-22): Pulse's mark, PULSE and the tagline on one line; System
        // Settings and the pin on the right
        RowLayout {
            id: head
            Layout.fillWidth: true
            spacing: panel.gu * 0.7
            PulseLogo {
                Layout.preferredWidth: panel.gu * 3.6
                Layout.preferredHeight: Layout.preferredWidth
            }
            PlasmaComponents.Label {
                text: i18n("PULSE")
                color: Kirigami.Theme.highlightColor
                font.pixelSize: panel.gu * 1.9
                font.weight: Font.DemiBold
                font.letterSpacing: panel.gu * 0.22
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                readonly property string a: Kirigami.Theme.highlightColor.toString()
                function word(w) { return w === "the" ? w : "<font color='" + a + "'><b>" + w[0] + "</b></font>" + w.slice(1); }
                textFormat: Text.StyledText
                text: ["Peek", "Under", "the", "Lovely", "System", "Engine"].map(word).join(" ")      // the name's wordplay stays English
                font.pixelSize: panel.gu * 0.95
                color: Kirigami.Theme.textColor
                clip: true
            }
            PlasmaComponents.ToolButton {
                icon.name: "configure"
                display: PlasmaComponents.AbstractButton.IconOnly
                text: i18n("System Settings")
                onClicked: panel.a.openSystemSettings()
                PlasmaComponents.ToolTip { text: i18n("KDE's System Settings") }
            }
            Pin { app: panel.a }
        }

        QQC2.ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth

            GridLayout {
                id: grid
                width: parent.width
                // cards per row (cols); the layout itself has 6 columns, so a last row that isn't full can
                // share the whole width (Markus 2026-12-23: "fill the gaps") – 3 cards in 2 columns:
                // the third spans both; 4 or 5 in 3 columns: the last ones share the row
                readonly property int cols: width >= panel.gu * 42 ? 3 : (width >= panel.gu * 22 ? 2 : 1)
                readonly property int nSmall: 3 + panel.a.gpusPresent.length + (panel.a.battery.pct !== undefined ? 1 : 0)
                function span(i) {
                    const rest = nSmall % cols;
                    return rest === 0 || i < nSmall - rest ? 6 / cols : 6 / rest;
                }
                columns: 6
                columnSpacing: Kirigami.Units.smallSpacing * 1.5
                rowSpacing: Kirigami.Units.smallSpacing * 1.5
                // the graphs square (Markus 2026-12-22): a small card's graph is as high as it is wide –
                // the card's width minus the values column (8.6 grid units), the gap and the margins; the
                // CPU card's graph gets the same height
                readonly property real cellW: (width - columnSpacing * (cols - 1)) / cols
                readonly property real rowH: Math.max(panel.gu * 5.5,
                    cellW - panel.gu * 8.6 - Kirigami.Units.smallSpacing * 3 - 2)

                // ---- CPU, with the core list ------------------------------------------------
                Card {
                    id: cpuCard
                    app: panel.a
                    Layout.columnSpan: 6                      // always the whole width: Pulse's name on the right
                    Layout.preferredWidth: 1
                    title: i18n("CPU")
                    device: ""
                    valuesLeft: true                         // values on the left, the history across the rest
                    rowHeight: grid.rowH
                    series: { panel.a.tick; return [panel.a.hist.cpu]; }
                    max: 100
                    pills: {
                        panel.a.tick;
                        const p = [panel.a.pct(panel.s("cpu"))];
                        const f = panel.ghz(panel.s("cpuFreq")); if (f) p.push(f);
                        if (panel.a.cpuTemperature > 0) p.push(Math.round(panel.a.cpuTemperature) + " °C");
                        return p;
                    }
                    fold: panel.a.threads > 1 ? (panel.a.coresOpen ? "▾ " : "▸ ") + i18np("%1 core", "%1 cores", panel.a.threads) : ""
                    onFoldClicked: panel.a.coresOpen = !panel.a.coresOpen
                    note: panel.topNote("cpu", v => v.toFixed(1) + " %")

                    // every core: number from 1, a short bar, %, clock, ° only where KDE reads one per core
                    GridLayout {
                        visible: panel.a.coresOpen
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        readonly property bool temps: { panel.a.tick; return panel.a.cores.some(c => c && c.tempV > 0); }
                        // numbered down the columns: 1 2 3 … in the first, then the next
                        flow: GridLayout.TopToBottom
                        readonly property int cols: Math.max(2, Math.floor(width / (panel.gu * (temps ? 10.4 : 8.8))))
                        rows: Math.max(1, Math.ceil(panel.a.cores.length / cols))
                        columnSpacing: panel.gu * 0.5
                        rowSpacing: 1
                        Repeater {
                            model: panel.a.coresOpen ? panel.a.cores.length : 0
                            RowLayout {
                                id: core
                                required property int index
                                readonly property var c: panel.a.cores[index]
                                readonly property real u: { panel.a.tick; return c ? c.usageV : NaN; }
                                Layout.fillWidth: true
                                spacing: Kirigami.Units.smallSpacing
                                PlasmaComponents.Label {
                                    text: core.index + 1
                                    opacity: 0.55
                                    font: Kirigami.Theme.smallFont
                                    horizontalAlignment: Text.AlignRight
                                    Layout.preferredWidth: panel.gu * 1.2
                                }
                                Rectangle {
                                    Layout.preferredWidth: panel.gu * 1.6
                                    height: 5; radius: 2.5
                                    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)
                                    Rectangle {
                                        width: parent.width * Math.max(0, Math.min(1, (isNaN(core.u) ? 0 : core.u) / 100))
                                        height: parent.height; radius: parent.radius
                                        color: Kirigami.Theme.highlightColor
                                    }
                                }
                                PlasmaComponents.Label {
                                    text: isNaN(core.u) ? "–" : Math.round(core.u) + "%"
                                    font: Kirigami.Theme.smallFont
                                    horizontalAlignment: Text.AlignRight
                                    Layout.preferredWidth: panel.gu * 1.8
                                }
                                PlasmaComponents.Label {
                                    text: { panel.a.tick; return core.c ? panel.ghz(core.c.freqV) : ""; }
                                    font: Kirigami.Theme.smallFont
                                    horizontalAlignment: Text.AlignRight
                                    Layout.preferredWidth: panel.gu * 3.0
                                }
                                PlasmaComponents.Label {
                                    visible: parent.parent.temps
                                    text: { panel.a.tick; return core.c && core.c.tempV > 0 ? Math.round(core.c.tempV) + "°" : ""; }
                                    font: Kirigami.Theme.smallFont
                                    opacity: 0.6
                                    horizontalAlignment: Text.AlignRight
                                    Layout.preferredWidth: panel.gu * 1.6
                                }
                                Item { Layout.fillWidth: true }
                            }
                        }
                    }
                }

                // ---- Memory -----------------------------------------------------------------
                Card {
                    app: panel.a
                    Layout.columnSpan: grid.span(0); Layout.preferredWidth: grid.span(0)
                    rowHeight: grid.rowH
                    title: i18n("Memory")
                    device: panel.a.bytes(panel.s("memTotal"))
                    series: { panel.a.tick; return [panel.a.hist.mem]; }
                    max: 100
                    pills: {
                        panel.a.tick;
                        const p = [panel.a.pct(panel.s("mem")), i18n("%1 used", panel.a.bytes(panel.s("memUsed")))];
                        const sw = panel.s("swap"); if (!isNaN(sw)) p.push(i18n("swap %1", panel.a.pct(sw)));
                        return p;
                    }
                    note: panel.topNote("mem", v => panel.a.bytes(v))
                }

                // ---- Disk -------------------------------------------------------------------
                Card {
                    app: panel.a
                    Layout.columnSpan: grid.span(1); Layout.preferredWidth: grid.span(1)
                    rowHeight: grid.rowH
                    title: i18n("Disk")
                    device: panel.a.diskName
                    series: { panel.a.tick; return [panel.a.hist.diskR, panel.a.hist.diskW]; }
                    pills: {
                        panel.a.tick;
                        const p = ["↓ " + panel.a.bytes(panel.s("diskR"), true), "↑ " + panel.a.bytes(panel.s("diskW"), true)];
                        const u = panel.s("disk"); if (!isNaN(u)) p.push(i18n("%1 full", panel.a.pct(u)));
                        return p;
                    }
                    note: i18n("read · write")
                }

                // ---- Network ----------------------------------------------------------------
                Card {
                    app: panel.a
                    Layout.columnSpan: grid.span(2); Layout.preferredWidth: grid.span(2)
                    rowHeight: grid.rowH
                    title: i18n("Network")
                    device: panel.a.netName
                    series: { panel.a.tick; return [panel.a.hist.netD, panel.a.hist.netU]; }
                    pills: { panel.a.tick; return ["↓ " + panel.a.bytes(panel.s("netD"), true), "↑ " + panel.a.bytes(panel.s("netU"), true)]; }
                    note: panel.a.netAddress
                }

                // ---- every GPU KDE finds ------------------------------------------------------
                Repeater {
                    model: panel.a.gpusPresent
                    Card {
                        required property var modelData
                        required property int index
                        app: panel.a
                        Layout.columnSpan: grid.span(3 + index); Layout.preferredWidth: grid.span(3 + index)
                        rowHeight: grid.rowH
                        readonly property var g: modelData
                        title: panel.a.gpusPresent.length > 1 ? i18n("GPU %1", g.n + 1) : i18n("GPU")
                        device: g.sensorName || panel.short(panel.a.gpuNames[g.n] || "")
                        series: { panel.a.tick; return [g.hist]; }
                        max: 100
                        pills: {
                            panel.a.tick;
                            const p = [panel.a.pct(g.usageV)];
                            const f = panel.ghz(g.freqV); if (f) p.push(f);
                            if (g.powerV > 0) p.push(g.powerV.toFixed(1) + " W");
                            if (g.tempV > 0) p.push(Math.round(g.tempV) + " °C");
                            return p;
                        }
                        note: { panel.a.tick; return g.vramTV > 0 ? i18n("VRAM %1 / %2", panel.a.bytes(g.vramV), panel.a.bytes(g.vramTV)) : ""; }
                    }
                }

                // ---- Battery, when there is one ----------------------------------------------
                Card {
                    visible: panel.a.battery.pct !== undefined
                    app: panel.a
                    Layout.columnSpan: grid.span(3 + panel.a.gpusPresent.length); Layout.preferredWidth: grid.span(3 + panel.a.gpusPresent.length)
                    rowHeight: grid.rowH
                    readonly property var b: panel.a.battery
                    title: i18n("Battery")
                    device: b.full > 0 ? Math.round(b.full / 1e6) + " Wh" : ""
                    series: []
                    pills: {
                        const p = [(b.pct ?? "–") + " %"];
                        if (b.watts > 0) p.push((b.state === "Discharging" ? "−" : "+") + b.watts.toFixed(1) + " W");
                        if (b.state === "Discharging" && b.watts > 0 && b.now > 0) {
                            const h = b.now / 1e6 / b.watts;
                            p.push(i18n("%1 h %2 m left", Math.floor(h), Math.round((h % 1) * 60)));
                        }
                        return p;
                    }
                    note: b.state === "Discharging" ? i18n("on battery") : (b.state === "Full" ? i18n("full") : (b.state === "Charging" ? i18n("charging") : (b.state || "")))
                }
            }
        }
    }
}
