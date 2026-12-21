// Pulse's mark (Markus 2026-12-22, version 1): a heartbeat in a ring, in the theme's accent. Drawn here
// (no picture file), so it stays sharp at every size and follows every theme and accent change.
//   PulseLogo { width: 24; height: 24 }
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: logo
    property color colour: Kirigami.Theme.highlightColor
    implicitWidth: Kirigami.Units.iconSizes.medium
    implicitHeight: implicitWidth
    Shape {
        width: 54; height: 54
        anchors.centerIn: parent
        scale: Math.min(logo.width, logo.height) / 54
        preferredRendererType: Shape.CurveRenderer
        ShapePath {                                   // the ring, faintly filled
            strokeColor: logo.colour
            strokeWidth: 1.8
            fillColor: Qt.rgba(logo.colour.r, logo.colour.g, logo.colour.b, 0.14)
            PathAngleArc { centerX: 27; centerY: 27; radiusX: 24; radiusY: 24; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {                                   // the heartbeat
            strokeColor: logo.colour
            strokeWidth: 2.8
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M9 28H18L22 20L27 38L32 14L36 28H45" }
        }
    }
}
