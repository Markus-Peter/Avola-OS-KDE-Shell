// Settings page of Gladsheim Desktop. Plasma fills the cfg_ properties from
// contents/config/main.xml and saves what this page writes back to them.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "../code/palettes.js" as Palettes

Kirigami.FormLayout {
    id: page
    twinFormLayouts: parentLayout

    property string cfg_Appearance
    property double cfg_Latitude
    property double cfg_Longitude
    property string cfg_Palette
    property bool cfg_LiveColours
    property string cfg_ColourPattern
    property string cfg_Colours
    property string cfg_ColourWindow
    property int cfg_SecondsPerColour
    property int cfg_GlowStrength

    readonly property var appearanceChoices: [
        { text: "Follow the colour scheme", value: "scheme" },
        { text: "Light", value: "light" },
        { text: "Dark", value: "dark" },
        { text: "Dynamic (sunrise and sunset)", value: "dynamic" }
    ]
    readonly property var paletteChoices: [ { text: "Follow the Gladsheim theme", value: "" } ]
        .concat(Palettes.PALETTES.map(p => ({ text: p.name, value: p.slug })))
    readonly property var patternChoices: [
        { text: "Fixed colour of the palette", value: "accent" },
        { text: "Cycle through all seven", value: "cycle" },
        { text: "Cycle through a chosen set", value: "subset" },
        { text: "Breathing glow in one colour", value: "breathing" },
        { text: "Random colour each time", value: "random" }
    ]
    readonly property var windowChoices: [
        { text: "All day", value: "always" },
        { text: "Only at night (fixed colour by day)", value: "night" }
    ]

    function chosen(slug) {
        return String(page.cfg_Colours).split(",").indexOf(slug) >= 0;
    }

    function setChosen(slug, on) {
        page.cfg_Colours = Palettes.SLUGS.filter(s => (s === slug ? on : page.chosen(s))).join(",");
    }

    function formatSeconds(s) {
        if (s < 60) return s + " s";
        if (s < 3600) return Math.round(s / 60) + " min";
        var h = Math.floor(s / 3600);
        var m = Math.round((s % 3600) / 60);
        return m === 0 ? h + " h" : h + " h " + m + " min";
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: "Light or dark picture:"
        model: page.appearanceChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_Appearance)
        onActivated: page.cfg_Appearance = currentValue
    }

    QQC2.TextField {
        Kirigami.FormData.label: "Latitude (north):"
        text: String(page.cfg_Latitude)
        validator: DoubleValidator { bottom: -89.9; top: 89.9; decimals: 4 }
        onEditingFinished: page.cfg_Latitude = Number(text)
    }

    QQC2.TextField {
        Kirigami.FormData.label: "Longitude (east):"
        text: String(page.cfg_Longitude)
        validator: DoubleValidator { bottom: -180; top: 180; decimals: 4 }
        onEditingFinished: page.cfg_Longitude = Number(text)
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: "Glow colour:"
        model: page.paletteChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_Palette)
        onActivated: page.cfg_Palette = currentValue
    }

    QQC2.CheckBox {
        Kirigami.FormData.label: "Live colours:"
        text: "The carving glows in changing colours"
        checked: page.cfg_LiveColours
        onToggled: page.cfg_LiveColours = checked
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: "Colour pattern:"
        enabled: page.cfg_LiveColours
        model: page.patternChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_ColourPattern)
        onActivated: page.cfg_ColourPattern = currentValue
    }

    ColumnLayout {
        Kirigami.FormData.label: "Colours in the cycle:"
        enabled: page.cfg_LiveColours && page.cfg_ColourPattern === "subset"
        spacing: 0

        Repeater {
            model: Palettes.PALETTES
            QQC2.CheckBox {
                required property var modelData
                text: modelData.name
                checked: page.chosen(modelData.slug)
                onToggled: page.setChosen(modelData.slug, checked)
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Time per colour:"
        enabled: page.cfg_LiveColours && page.cfg_ColourPattern !== "accent"

        QQC2.Slider {
            Layout.fillWidth: true
            from: 5
            to: 21600
            stepSize: 5
            value: page.cfg_SecondsPerColour
            onMoved: page.cfg_SecondsPerColour = Math.round(value)
        }
        QQC2.Label {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 6
            text: page.formatSeconds(page.cfg_SecondsPerColour)
        }
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: "When the colours change:"
        enabled: page.cfg_LiveColours
        model: page.windowChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_ColourWindow)
        onActivated: page.cfg_ColourWindow = currentValue
    }

    RowLayout {
        Kirigami.FormData.label: "Glow strength:"

        QQC2.Slider {
            Layout.fillWidth: true
            from: 0
            to: 100
            stepSize: 5
            value: page.cfg_GlowStrength
            onMoved: page.cfg_GlowStrength = Math.round(value)
        }
        QQC2.Label {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 3
            text: page.cfg_GlowStrength + " %"
        }
    }
}
