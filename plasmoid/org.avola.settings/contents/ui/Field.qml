// One setting on one line: a short label on the left, the control(s) on the right.
//   Field { label: "Top bar"; Seg { … } }
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

RowLayout {
    id: f
    property string label
    default property alias content: holder.data
    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing
    PlasmaComponents.Label {
        text: f.label
        font: Kirigami.Theme.smallFont
        opacity: 0.75
        wrapMode: Text.WordWrap
        maximumLineCount: 2
        Layout.preferredWidth: Kirigami.Units.gridUnit * 4.2
        Layout.maximumWidth: Kirigami.Units.gridUnit * 4.2
    }
    RowLayout {
        id: holder
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
    }
}
