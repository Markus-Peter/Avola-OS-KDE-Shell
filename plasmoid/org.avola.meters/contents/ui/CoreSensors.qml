// One CPU core's sensors (cpu/cpu<n>/…) for the core list; made only while the list is open.
import QtQuick
import org.kde.ksysguard.sensors as Sensors

Item {
    id: c
    property int n: 0
    visible: false
    function num(s) { return s && s.value !== undefined && s.value !== null && !isNaN(Number(s.value)) ? Number(s.value) : NaN; }
    Sensors.Sensor { id: usage; sensorId: "cpu/cpu" + c.n + "/usage";       updateRateLimit: 1000 }
    Sensors.Sensor { id: freq;  sensorId: "cpu/cpu" + c.n + "/frequency";   updateRateLimit: 2000 }
    Sensors.Sensor { id: temp;  sensorId: "cpu/cpu" + c.n + "/temperature"; updateRateLimit: 2000 }
    readonly property real usageV: num(usage)
    readonly property real freqV: num(freq)
    readonly property real tempV: num(temp)
}
