// Avola Meters – top bar, right of the Center: a settings button, then
// CPU · GPU · RAM · CPU ° · GPU ° · NET. Click opens the panel on the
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
    // The pin in the opened panel (Pin.qml): KDE's own "keep open" switch, kept in the config
    property bool pinned: Plasmoid.configuration.pin
    onPinnedChanged: if (Plasmoid.configuration.pin !== pinned) Plasmoid.configuration.pin = pinned
    hideOnWindowDeactivate: !pinned
    // Bar buttons: icon size (share of the bar height) and pill strength – set from Settings
    // through avola-dock buttons, which writes this widget's config and reloads it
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
    Sensors.Sensor { id: netDown;   sensorId: "network/all/download";        updateRateLimit: 1000 }
    Sensors.Sensor { id: netUp;     sensorId: "network/all/upload";          updateRateLimit: 1000 }
    // The opened panel (Markus 2026-12-22): disk, the CPU's thread count, every GPU, every core
    Sensors.Sensor { id: diskRead;  sensorId: "disk/all/read";               updateRateLimit: 1000; enabled: root.expanded }
    Sensors.Sensor { id: diskWrite; sensorId: "disk/all/write";              updateRateLimit: 1000; enabled: root.expanded }
    Sensors.Sensor { id: diskPct;   sensorId: "disk/all/usedPercent";        updateRateLimit: 10000; enabled: root.expanded }
    Sensors.Sensor { id: swapPct;   sensorId: "memory/swap/usedPercent";     updateRateLimit: 2000; enabled: root.expanded }
    Sensors.Sensor { id: cpuCount;  sensorId: "cpu/all/cpuCount";            updateRateLimit: 60000 }
    // GPUs: gpu0 … gpu3, each shown when it has values (the ROG's RTX appears by itself)
    property var gpus: []
    Instantiator {
        model: 4
        delegate: GpuSensors { n: index; live: index === 0 || root.expanded }
        onObjectAdded: (i, o) => { const g = root.gpus.slice(); g[i] = o; root.gpus = g; }
    }
    readonly property var gpusPresent: { tick; return gpus.filter(g => g && g.present); }
    // Every core (cpu/cpu<n>/…) – only while the panel is open and the core list unfolded
    readonly property int threads: { const v = num(cpuCount); return isNaN(v) ? 0 : Math.round(v); }
    property bool coresOpen: Plasmoid.configuration.coresOpen
    onCoresOpenChanged: if (Plasmoid.configuration.coresOpen !== coresOpen) Plasmoid.configuration.coresOpen = coresOpen
    property var cores: []
    Instantiator {
        model: root.expanded && root.coresOpen ? root.threads : 0
        delegate: CoreSensors { n: index }
        onObjectAdded: (i, o) => { const c = root.cores.slice(); c[i] = o; root.cores = c; }
        onObjectRemoved: (i, o) => { root.cores = root.cores.filter(x => x !== o); }
    }

    readonly property var sensors: ({
        cpu: cpuUsage, cpuFreq: cpuFreq, gpu: gpuUsage, gpuTemp: gpuTemp, gpuVram: gpuVram, gpuVramT: gpuVramT,
        mem: memPct, memUsed: memUsed, memTotal: memTotal,
        netD: netDown, netU: netUp, diskR: diskRead, diskW: diskWrite, disk: diskPct, swap: swapPct })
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
    property var hist: ({ cpu: [], gpu: [], mem: [], netD: [], netU: [], diskR: [], diskW: [] })
    function push(a, v) { a.push(isNaN(v) ? 0 : v); if (a.length > historyLength) a.shift(); }
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            const h = root.hist;
            root.push(h.cpu, root.num(cpuUsage));
            root.push(h.gpu, root.num(gpuUsage));
            root.push(h.mem, root.num(memPct));
            root.push(h.netD, root.num(netDown));
            root.push(h.netU, root.num(netUp));
            root.push(h.diskR, root.num(diskRead));
            root.push(h.diskW, root.num(diskWrite));
            root.gpus.forEach(g => { if (g && g.present) root.push(g.hist, g.usageV); });
            root.tick++;
        }
    }
    property int tick: 0             // the graphs repaint when it changes

    // --- Device names, read once (shown on the cards) --------------------------------
    property string cpuName: ""
    property string gpuName: ""
    property string netName: ""
    Component.onCompleted: {
        exec.run("sed -n 's/^model name[[:space:]]*:[[:space:]]*//p' /proc/cpuinfo | head -n1", (c, o) => root.cpuName = o.trim());
        exec.run("lspci 2>/dev/null | sed -n 's/.*\\(VGA compatible controller\\|3D controller\\|Display controller\\): //p' | head -n1",
                 (c, o) => root.gpuName = o.trim().replace(/ \(rev [0-9a-f]+\)$/, ""));
        exec.run("ip route show default 2>/dev/null | awk '{print $5; exit}'", (c, o) => root.netName = o.trim());
        exec.run("lspci 2>/dev/null | sed -n 's/.*\\(VGA compatible controller\\|3D controller\\|Display controller\\): //p'",
                 (c, o) => root.gpuNames = o.trim().split("\n").map(x => x.replace(/ \(rev [0-9a-f]+\)$/, "")));
        // the disk the system runs from (bootc: /sysroot), as "nvme0n1 · 1T"
        exec.run("d=$(findmnt -no SOURCE /sysroot 2>/dev/null || findmnt -no SOURCE /); d=${d%%[*}; "
                 + "p=$(lsblk -no PKNAME \"$d\" 2>/dev/null | head -n1); [ -n \"$p\" ] || p=$(basename \"$d\"); "
                 + "echo \"$p · $(lsblk -dno SIZE /dev/$p 2>/dev/null | tr -d ' ')\"",
                 (c, o) => root.diskName = o.trim().replace(/ · $/, ""));
    }

    // GPU names in lspci's order (gpu0, gpu1 …) when KDE's sensor has none; the disk; the address
    property var gpuNames: []
    property string diskName: ""
    property string netAddress: ""
    // While the panel is open: the busiest app for CPU and memory (ps – KDE's process list is not
    // reachable from a widget without its private module), the battery (the kernel's own values)
    property var topApps: ({})
    property var battery: ({})
    Timer {
        interval: 2000; running: root.expanded; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.exec.run("ps -eo pcpu=,comm= --sort=-pcpu | head -n1; ps -eo rss=,comm= --sort=-rss | head -n1", (c, o) => {
                const l = o.trim().split("\n").map(x => x.trim().split(/\s+/));
                const t = {};
                if (l[0] && l[0].length > 1) t.cpu = { name: l[0].slice(1).join(" "), v: parseFloat(l[0][0]) };
                if (l[1] && l[1].length > 1) t.mem = { name: l[1].slice(1).join(" "), v: parseFloat(l[1][0]) * 1024 };
                root.topApps = t;
            });
        }
    }
    Timer {
        interval: 5000; running: root.expanded; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.exec.run("for b in /sys/class/power_supply/BAT*; do [ -d \"$b\" ] || continue; "
                + "echo \"$(cat $b/capacity 2>/dev/null) $(cat $b/status 2>/dev/null) $(cat $b/power_now 2>/dev/null || echo 0) "
                + "$(cat $b/energy_now 2>/dev/null || echo 0) $(cat $b/energy_full 2>/dev/null || echo 0)\"; break; done", (c, o) => {
                const f = o.trim().split(/\s+/);
                if (f.length < 2 || f[0] === "") { root.battery = {}; return; }
                root.battery = { pct: parseInt(f[0]), state: f[1], watts: parseInt(f[2]) / 1e6,
                                 now: parseInt(f[3]), full: parseInt(f[4]) };
            });
            if (root.netName)
                root.exec.run("ip -4 -o addr show dev " + root.netName + " 2>/dev/null | awk '{print $4; exit}'",
                              (c, o) => root.netAddress = o.trim().replace(/\/.*/, ""));
        }
    }
    function openSystemMonitor() { exec.run("plasma-systemmonitor >/dev/null 2>&1 &", null); }
    function openSystemSettings() { exec.run("systemsettings >/dev/null 2>&1 &", null); }

    toolTipMainText: "System"
    toolTipSubText: "CPU " + pct(num(cpuUsage)) + " · RAM " + pct(num(memPct)) + " – click for graphs, ⚙ for System Settings"

    preferredRepresentation: compactRepresentation
    compactRepresentation: Bar { app: root }
    fullRepresentation: Panel { app: root }
}
