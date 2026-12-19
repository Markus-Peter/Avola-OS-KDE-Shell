// Gladsheim Meters – top bar, right of the Center: a settings button, then
// CPU · GPU · RAM · CPU ° · GPU ° · DISK · NET. Click opens the panel on the
// right half: one card per resource with a graph over time (COSMIC style).
//
// KDE first (Markus, 2026-12-13): every value comes from KDE's own sensor
// service (ksystemstats, the same as KDE's System Monitor) – no measuring of
// our own. "Details" opens KDE's System Monitor.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through gladsheim-dock buttons, which writes this widget's config and reloads it
    readonly property real iconScale: Math.max(0.5, Math.min(1, (Plasmoid.configuration.buttonSize || 70) / 100))
    readonly property real pillOpacity: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonOpacity ?? 12) / 100))
    // Pill roundness (Settings → Panels): share of a full round end, 0 = square, 1 = round
    readonly property real pillRound: Math.max(0, Math.min(1, (Plasmoid.configuration.buttonRadius ?? 100) / 100))

    Exec { id: execSource }
    readonly property var exec: execSource

    // --- KDE's sensors (ids as KDE's System Monitor names them) -------------------
    Sensors.Sensor { id: cpuUsage;  sensorId: "cpu/all/usage";               updateRateLimit: 1000 }
    Sensors.Sensor { id: cpuTempA;  sensorId: "cpu/all/averageTemperature";  updateRateLimit: 2000 }
    Sensors.Sensor { id: cpuTempB;  sensorId: "cpu/cpu0/temperature";        updateRateLimit: 2000 }
    Sensors.Sensor { id: cpuFreq;   sensorId: "cpu/all/averageFrequency";    updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuUsage;  sensorId: "gpu/gpu0/usage";              updateRateLimit: 1000 }
    Sensors.Sensor { id: gpuTemp;   sensorId: "gpu/gpu0/temperature";        updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuVram;   sensorId: "gpu/gpu0/usedVram";           updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuVramT;  sensorId: "gpu/gpu0/totalVram";          updateRateLimit: 10000 }
    Sensors.Sensor { id: memPct;    sensorId: "memory/physical/usedPercent"; updateRateLimit: 1000 }
    Sensors.Sensor { id: memUsed;   sensorId: "memory/physical/used";        updateRateLimit: 2000 }
    Sensors.Sensor { id: memTotal;  sensorId: "memory/physical/total";       updateRateLimit: 10000 }
    Sensors.Sensor { id: diskRead;  sensorId: "disk/all/read";               updateRateLimit: 1000 }
    Sensors.Sensor { id: diskWrite; sensorId: "disk/all/write";              updateRateLimit: 1000 }
    Sensors.Sensor { id: diskPct;   sensorId: "disk/all/usedPercent";        updateRateLimit: 10000 }
    Sensors.Sensor { id: netDown;   sensorId: "network/all/download";        updateRateLimit: 1000 }
    Sensors.Sensor { id: netUp;     sensorId: "network/all/upload";          updateRateLimit: 1000 }

    readonly property var sensors: ({
        cpu: cpuUsage, cpuFreq: cpuFreq, gpu: gpuUsage, gpuTemp: gpuTemp, gpuVram: gpuVram, gpuVramT: gpuVramT,
        mem: memPct, memUsed: memUsed, memTotal: memTotal, diskR: diskRead, diskW: diskWrite, diskPct: diskPct,
        netD: netDown, netU: netUp })
    function sensor(k) { return sensors[k]; }

    function ok(s) { return s && s.value !== undefined && s.value !== null && !isNaN(Number(s.value)); }
    function num(s) { return ok(s) ? Number(s.value) : NaN; }

    // Short texts for the bar and the cards
    function pct(v) { return isNaN(v) ? "–" : Math.round(v) + "%"; }
    function deg(v) { return isNaN(v) || v <= 0 ? "–" : Math.round(v) + "°"; }
    function bytes(v, perSecond) {
        if (isNaN(v)) return "–";
        const u = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (v >= 1000 && i < u.length - 1) { v /= 1000; i++; }
        const t = (v >= 100 || i === 0) ? Math.round(v) : v.toFixed(1);
        return t + " " + u[i] + (perSecond ? "/s" : "");
    }

    readonly property real cpuTemperature: ok(cpuTempA) && num(cpuTempA) > 0 ? num(cpuTempA) : num(cpuTempB)
    readonly property bool hasGpu: ok(gpuUsage) || ok(gpuTemp)

    // --- History for the graphs: one sample a second, two minutes kept ---------------
    readonly property int historyLength: 120
    property var hist: ({ cpu: [], gpu: [], mem: [], diskR: [], diskW: [], netD: [], netU: [] })
    function push(a, v) { a.push(isNaN(v) ? 0 : v); if (a.length > historyLength) a.shift(); }
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            const h = root.hist;
            root.push(h.cpu, root.num(cpuUsage));
            root.push(h.gpu, root.num(gpuUsage));
            root.push(h.mem, root.num(memPct));
            root.push(h.diskR, root.num(diskRead));
            root.push(h.diskW, root.num(diskWrite));
            root.push(h.netD, root.num(netDown));
            root.push(h.netU, root.num(netUp));
            root.tick++;
        }
    }
    property int tick: 0             // the graphs repaint when it changes

    // --- Device names, read once (shown on the cards) --------------------------------
    property string cpuName: ""
    property string gpuName: ""
    property string diskName: ""
    property string netName: ""
    Component.onCompleted: {
        exec.run("sed -n 's/^model name[[:space:]]*:[[:space:]]*//p' /proc/cpuinfo | head -n1", (c, o) => root.cpuName = o.trim());
        exec.run("lspci 2>/dev/null | sed -n 's/.*\\(VGA compatible controller\\|3D controller\\|Display controller\\): //p' | head -n1",
                 (c, o) => root.gpuName = o.trim().replace(/ \(rev [0-9a-f]+\)$/, ""));
        exec.run("lsblk -dno MODEL,SIZE $(findmnt -no SOURCE /sysroot 2>/dev/null | sed 's/\\[.*//' | xargs -r lsblk -no PKNAME 2>/dev/null | head -n1 | sed 's|^|/dev/|') 2>/dev/null | head -n1",
                 (c, o) => root.diskName = o.trim().replace(/\s+/g, " "));
        exec.run("ip route show default 2>/dev/null | awk '{print $5; exit}'", (c, o) => root.netName = o.trim());
    }

    function openSystemMonitor() { exec.run("plasma-systemmonitor >/dev/null 2>&1 &", null); }
    function openSystemSettings() { exec.run("systemsettings >/dev/null 2>&1 &", null); }

    toolTipMainText: "System"
    toolTipSubText: "CPU " + pct(num(cpuUsage)) + " · RAM " + pct(num(memPct)) + " – click for graphs, ⚙ for System Settings"

    preferredRepresentation: compactRepresentation
    compactRepresentation: Bar { app: root }
    fullRepresentation: Panel { app: root }
}
