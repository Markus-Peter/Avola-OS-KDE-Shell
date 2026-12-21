// Copy of Avola Center's Glyph.qml (keep both in step) plus the Avola menu's own:
// "images" (image switcher: three stacked discs, Markus 2026-12-21), "sliders" (Avola settings), "run" / "stand" (animations), "lock".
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
        "bell":          { stroke: bell, fill: "" },
        // animations (avola-animations): on = a ball with motion lines; off (calm) = the ball, paused
        // animations (Markus 2026-12-21): a person running (on) / standing (off)
        "run":           { stroke: "M17 4.5a2 2 0 1 1-4 0a2 2 0 1 1 4 0Z M13.5 8L11 14 M13 9.5L17 11.5 M13 9.5L9 9 M11 14L15 16L14 20.5 M11 14L8 17L5 16", fill: "" },
        "stand":         { stroke: "M14 4.5a2 2 0 1 1-4 0a2 2 0 1 1 4 0Z M12 8V14 M12 9L9.5 13.5 M12 9L14.5 13.5 M12 14L10.5 20.5 M12 14L13.5 20.5", fill: "" },
        // the lock button: a padlock
        "lock":          { stroke: "M7 11h10v9H7Z M9 11V8a3 3 0 0 1 6 0v3", fill: "" },
        "bell-off":      { stroke: bell + " M3.5 3.5l17 17", fill: "" },
        // tiling off: two floating windows; on: windows side by side
        "float":         { stroke: "M3.5 5.5h11v8h-11Z M9.5 10.5h11v8h-11Z", fill: "" },
        // tiling on: four tiles (Markus 2026-12-21)
        // bars on the screen edge (avola-dock edge): attached = the bar flush at the frame's top,
        // floating = the bar with a gap all around
        "bars-attach":   { stroke: frame, fill: "M3 4.5h18v4H3Z" },
        "bars-float":    { stroke: frame, fill: "M5.5 7h13v2.6h-13Z" },
        "tile":          { stroke: "M4.5 4.5h6v6h-6Z M13.5 4.5h6v6h-6Z M4.5 13.5h6v6h-6Z M13.5 13.5h6v6h-6Z", fill: "" },
        "layout-top":    { stroke: frame + " M9 16.5h6", fill: "M3 4.5h18v3.5H3Z" },
        "layout-bottom": { stroke: frame, fill: "M3 16h18v3.5H3Z" },
        "buttons-right": { stroke: frame + " M3 9h18",
                           fill: "M13.3 6h1.6v1.6h-1.6Z M15.9 6h1.6v1.6h-1.6Z M18.5 6h1.6v1.6h-1.6Z" },
        // power buttons (PowerBlock): shut down, restart, log out
        // Avola menu: the system images (stacked layers) and the settings (sliders)
        "images":        { stroke: "M3 7a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z M9.8 7a2.2 .9 0 1 0 4.4 0a2.2 .9 0 1 0-4.4 0Z M3 12a9 3.6 0 0 0 18 0 M3 17a9 3.6 0 0 0 18 0", fill: "" },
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
