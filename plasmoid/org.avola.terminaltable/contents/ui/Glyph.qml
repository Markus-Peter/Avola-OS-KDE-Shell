// Copy of the Avola menu's Glyph.qml (org.avola.settings – keep in step) plus the Terminal
// Table's own: "terminal", "code" (Claude), "server" (Claude local), "chat" (local AI chat) –
// Markus 2026-12-21: the bar buttons in the bar-icon colour, not in the icon theme's colours.
// Avola's own line icons for the quick toggles, drawn on a 24×24 grid in
// any colour (so they follow the theme and turn white on the accent colour).
// Add an icon: a "stroke" path for lines and an optional "fill" path, both in
// SVG path syntax.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: glyph
    property string name
    property color color: Kirigami.Theme.textColor

    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: implicitWidth

    readonly property string frame: "M3 4.5h18v15H3Z"
    readonly property string cup: "M5 10h11v4.5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5Z"
    readonly property string bell: "M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2h-15Z M10 20.5a2 2 0 0 0 4 0"

    readonly property var icons: ({
        // caffeine off: an empty cup; on: a full cup with steam
        "cup-empty":     { stroke: cup + " M16 11.5h1.2a2.6 2.6 0 0 1 0 5.2H15.5 M4 21.5h13", fill: "" },
        "cup-full":      { stroke: cup + " M16 11.5h1.2a2.6 2.6 0 0 1 0 5.2H15.5 M4 21.5h13"
                                   + " M8 2.8c-1.2 1.2 1.2 2.4 0 3.8 M10.8 2.8c-1.2 1.2 1.2 2.4 0 3.8 M13.6 2.8c-1.2 1.2 1.2 2.4 0 3.8",
                           fill: cup },
        "terminal":      { stroke: "M3.5 5h17v14h-17Z M7 9.5l3 2.5-3 2.5 M12 15h5", fill: "" },
        "code":          { stroke: "M8.5 7.5l-5 4.5 5 4.5 M15.5 7.5l5 4.5-5 4.5 M13.5 5l-3 14", fill: "" },
        "server":        { stroke: "M4 4.5h16v6H4Z M4 13.5h16v6H4Z M7 7.5h0.5 M7 16.5h0.5", fill: "" },
        "chat":          { stroke: "M4 5h16v11H10l-4 3.5V16H4Z M8 9.5h8 M8 12.5h5", fill: "" },
        "bell":          { stroke: bell, fill: "" },
        // animations (avola-animations): on = a ball with motion lines; off (calm) = the ball, paused
        "motion":        { stroke: "M15 7.5a4.5 4.5 0 1 1 0 9a4.5 4.5 0 1 1 0-9Z M2.5 9h6 M4 12h4.5 M2.5 15h6", fill: "" },
        "still":         { stroke: "M12 4a8 8 0 1 1 0 16a8 8 0 1 1 0-16Z M10 9v6 M14 9v6", fill: "" },
        "bell-off":      { stroke: bell + " M3.5 3.5l17 17", fill: "" },
        // tiling off: two floating windows; on: windows side by side
        "float":         { stroke: "M3.5 5.5h11v8h-11Z M9.5 10.5h11v8h-11Z", fill: "" },
        "tile":          { stroke: frame + " M12 4.5v15 M12 12h9", fill: "M3 4.5h9v15H3Z" },
        "layout-top":    { stroke: frame + " M9 16.5h6", fill: "M3 4.5h18v3.5H3Z" },
        "layout-bottom": { stroke: frame, fill: "M3 16h18v3.5H3Z" },
        "buttons-right": { stroke: frame + " M3 9h18",
                           fill: "M13.3 6h1.6v1.6h-1.6Z M15.9 6h1.6v1.6h-1.6Z M18.5 6h1.6v1.6h-1.6Z" },
        // power buttons (PowerBlock): shut down, restart, log out
        // Avola menu: the system images (stacked layers) and the settings (sliders)
        "images":        { stroke: "M3 6.5a6.5 2.6 0 1 0 13 0a6.5 2.6 0 1 0-13 0Z M6 10.5a6.5 2.6 0 1 0 13 0a6.5 2.6 0 1 0-13 0Z M9 14.5a6.5 2.6 0 1 0 13 0a6.5 2.6 0 1 0-13 0Z M3 20.5h17 M17.5 18.5l2.5 2l-2.5 2", fill: "" },
        "sliders":       { stroke: "M4 7.5h9 M17.5 7.5h2.5 M15.3 5.2v4.6 M4 16.5h3 M11.5 16.5h8.5 M9.2 14.2v4.6", fill: "" },
        "power":         { stroke: "M12 3.5v8 M7.2 6.6a7.5 7.5 0 1 0 9.6 0", fill: "" },
        "restart":       { stroke: "M19.5 12a7.5 7.5 0 1 1-2.2-5.3 M19.5 3.8v4.6h-4.6", fill: "" },
        "logout":        { stroke: "M10.5 4.5H5v15h5.5 M14.5 8l4 4-4 4 M18.5 12H9", fill: "" },
        "buttons-left":  { stroke: frame + " M3 9h18",
                           fill: "M3.9 6h1.6v1.6H3.9Z M6.5 6h1.6v1.6H6.5Z M9.1 6h1.6v1.6H9.1Z" }
    })
    readonly property var icon: icons[name] || { stroke: frame, fill: "" }

    Shape {
        width: 24
        height: 24
        scale: glyph.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: glyph.icon.fill ? Qt.rgba(glyph.color.r, glyph.color.g, glyph.color.b, 0.55) : "transparent"
            PathSvg { path: glyph.icon.fill || "M0 0" }
        }
        ShapePath {
            strokeWidth: 1.7
            strokeColor: glyph.color
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.icon.stroke }
        }
    }
}
