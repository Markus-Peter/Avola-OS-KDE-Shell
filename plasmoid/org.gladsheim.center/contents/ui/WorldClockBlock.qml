// World clock: up to 4 places, kept in the widget's own setting (worldClocks). Times come
// from Plasma's time service – the same one KDE's Digital Clock uses for its time zones.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: wc
    property var app
    property var card
    spacing: Kirigami.Units.smallSpacing

    readonly property var zones: Plasmoid.configuration.worldClocks || []
    property bool adding: false

    P5Support.DataSource {
        id: time
        engine: "time"
        connectedSources: wc.zones
        interval: 60000
        intervalAlignment: P5Support.Types.AlignToMinute
    }

    function city(z) { return z.split("/").pop().replace(/_/g, " "); }
    // the zone's time, worked out from its offset to UTC (seconds)
    function timeIn(z) {
        const d = time.data[z];
        if (!d || d["Offset"] === undefined || !wc.app) return "–";
        const t = new Date(wc.app.now.getTime() + d["Offset"] * 1000);
        const hh = t.getUTCHours(), mm = t.getUTCMinutes();
        return (hh < 10 ? "0" : "") + hh + ":" + (mm < 10 ? "0" : "") + mm;
    }
    function dayNote(z) {
        const d = time.data[z];
        if (!d || d["Offset"] === undefined || !wc.app) return "";
        const there = new Date(wc.app.now.getTime() + d["Offset"] * 1000);
        const here = new Date(wc.app.now.getTime() - wc.app.now.getTimezoneOffset() * 60000);
        const diff = Math.round((Date.UTC(there.getUTCFullYear(), there.getUTCMonth(), there.getUTCDate())
                               - Date.UTC(here.getUTCFullYear(), here.getUTCMonth(), here.getUTCDate())) / 86400000);
        return diff > 0 ? "tomorrow" : diff < 0 ? "yesterday" : "";
    }
    function setZones(list) { Plasmoid.configuration.worldClocks = list; }

    Repeater {
        model: wc.zones
        delegate: RowLayout {
            required property string modelData
            Layout.fillWidth: true
            PlasmaComponents.Label { text: wc.city(modelData); Layout.fillWidth: true; elide: Text.ElideRight }
            PlasmaComponents.Label { text: wc.dayNote(modelData); opacity: 0.6; font: Kirigami.Theme.smallFont }
            PlasmaComponents.Label { text: wc.timeIn(modelData); font.weight: Font.DemiBold }
            PlasmaComponents.ToolButton {
                icon.name: "edit-delete-remove"
                display: PlasmaComponents.AbstractButton.IconOnly
                text: "Remove"
                onClicked: wc.setZones(wc.zones.filter(z => z !== modelData))
            }
        }
    }

    PlasmaComponents.Label {
        visible: wc.zones.length === 0 && !wc.adding
        text: "No places yet."
        opacity: 0.6
    }

    PlasmaComponents.ToolButton {
        visible: !wc.adding && wc.zones.length < 4
        icon.name: "list-add"
        text: "Add a place"
        onClicked: { wc.adding = true; search.text = ""; search.forceActiveFocus(); }
    }

    // Adding: type a city, pick it from the time zones Plasma knows
    PlasmaComponents.TextField {
        id: search
        visible: wc.adding
        Layout.fillWidth: true
        placeholderText: "City, e.g. Tokyo"
        onActiveFocusChanged: if (wc.app) wc.app.keepOpen = activeFocus
        Keys.onEscapePressed: wc.adding = false
        onAccepted: if (matches.count > 0) wc.pick(matches.model[0])
    }
    readonly property var allZones: time.sources.filter(z => z.indexOf("/") > 0)
    ListView {
        id: matches
        visible: wc.adding && search.text.length >= 2
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(count, 4) * Kirigami.Units.gridUnit * 1.6
        clip: true
        model: search.text.length < 2 ? [] : wc.allZones.filter(z =>
            z.toLowerCase().replace(/_/g, " ").indexOf(search.text.toLowerCase()) >= 0).slice(0, 20)
        delegate: PlasmaComponents.ItemDelegate {
            required property string modelData
            width: ListView.view.width
            text: wc.city(modelData) + "  ·  " + modelData
            onClicked: wc.pick(modelData)
        }
    }
    Item { Layout.fillHeight: true }        // keeps the rows at the top

    function pick(z) {
        if (wc.zones.indexOf(z) < 0) wc.setZones(wc.zones.concat([z]).slice(0, 4));
        wc.adding = false;
        if (wc.app) wc.app.keepOpen = false;
    }
}
