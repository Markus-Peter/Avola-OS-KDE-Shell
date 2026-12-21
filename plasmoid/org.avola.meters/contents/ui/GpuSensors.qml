// One GPU's sensors (gpu/gpu<n>/…, KDE's sensor service). main.qml makes one for gpu0 … gpu3; a GPU
// counts as there when its usage or temperature has a value (none in a VM) – so the ROG's second GPU
// gets its own card by itself.
import QtQuick
import org.kde.ksysguard.sensors as Sensors

Item {
    id: g
    property int n: 0
    property bool live: true                   // only while the panel is open (gpu0 always: the bar)
    visible: false
    function ok(s) { return s && s.value !== undefined && s.value !== null && !isNaN(Number(s.value)); }
    function num(s) { return ok(s) ? Number(s.value) : NaN; }
    readonly property bool present: ok(usage) || ok(temp)
    readonly property string sensorName: name.value !== undefined && name.value !== null ? String(name.value) : ""
    Sensors.Sensor { id: usage; sensorId: "gpu/gpu" + g.n + "/usage";         updateRateLimit: 1000; enabled: g.live }
    Sensors.Sensor { id: temp;  sensorId: "gpu/gpu" + g.n + "/temperature";   updateRateLimit: 2000; enabled: g.live }
    Sensors.Sensor { id: freq;  sensorId: "gpu/gpu" + g.n + "/coreFrequency"; updateRateLimit: 2000; enabled: g.live }
    Sensors.Sensor { id: power; sensorId: "gpu/gpu" + g.n + "/power";         updateRateLimit: 2000; enabled: g.live }
    Sensors.Sensor { id: vram;  sensorId: "gpu/gpu" + g.n + "/usedVram";      updateRateLimit: 2000; enabled: g.live }
    Sensors.Sensor { id: vramT; sensorId: "gpu/gpu" + g.n + "/totalVram";     updateRateLimit: 10000; enabled: g.live }
    Sensors.Sensor { id: name;  sensorId: "gpu/gpu" + g.n + "/name";          updateRateLimit: 60000; enabled: g.live }
    readonly property real usageV: num(usage)
    readonly property real tempV: num(temp)
    readonly property real freqV: num(freq)
    readonly property real powerV: num(power)
    readonly property real vramV: num(vram)
    readonly property real vramTV: num(vramT)
    property var hist: []
}
