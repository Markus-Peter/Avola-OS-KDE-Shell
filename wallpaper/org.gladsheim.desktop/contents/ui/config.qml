import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root
    property alias cfg_Mode: mode.currentIndex
    property alias cfg_SecondsPerColour: speed.value

    Kirigami.FormLayout {
        Layout.fillWidth: true
        QQC2.ComboBox {
            id: mode
            Kirigami.FormData.label: "Picture:"
            model: ["Follow the colour scheme", "Always dark", "Always light"]
        }
        QQC2.SpinBox {
            id: speed
            Kirigami.FormData.label: "Seconds per colour:"
            from: 5; to: 86400; stepSize: 60
        }
        QQC2.Label {
            text: "3600 = one hour per colour. Set it to 10 to watch the cycle."
            opacity: 0.7
        }
    }
}
