// A row of mutually exclusive buttons (segmented choice).
//   Seg { options: [["std1", "Breeze"], ["std2", "Smooth"]]; value: "std1"; onPicked: (v) => … }
// The lit button follows `value`; a click only emits picked() – the owner sets value.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

RowLayout {
    id: seg
    property var options: []          // [[value, label], …]
    property string value: ""
    property bool enabledAll: true
    signal picked(string value)

    spacing: 2
    Repeater {
        model: seg.options
        PlasmaComponents.Button {
            required property var modelData
            Layout.fillWidth: true
            text: modelData[1]
            checked: seg.value === modelData[0]
            enabled: seg.enabledAll
            onClicked: seg.picked(modelData[0])
        }
    }
}
