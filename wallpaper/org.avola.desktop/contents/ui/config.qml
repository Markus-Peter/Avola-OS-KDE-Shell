// Settings page of Avola Desktop. Plasma fills the cfg_ properties from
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
        { text: i18n("Follow the colour scheme"), value: "scheme" },
        { text: i18n("Light"), value: "light" },
        { text: i18n("Dark"), value: "dark" },
        { text: i18n("Dynamic (sunrise and sunset)"), value: "dynamic" }
    ]
    readonly property var paletteChoices: [ { text: i18n("Follow the Avola theme"), value: "" } ]
        .concat(Palettes.PALETTES.map(p => ({ text: p.name, value: p.slug })))
    readonly property var patternChoices: [
        { text: i18n("Fixed colour of the palette"), value: "accent" },
        { text: i18n("Cycle through all seven"), value: "cycle" },
        { text: i18n("Cycle through a chosen set"), value: "subset" },
        { text: i18n("Breathing glow in one colour"), value: "breathing" },
        { text: i18n("Random colour each time"), value: "random" }
    ]
    readonly property var windowChoices: [
        { text: i18n("All day"), value: "always" },
        { text: i18n("Only at night (fixed colour by day)"), value: "night" }
    ]

    function chosen(slug) {
        return String(page.cfg_Colours).split(",").indexOf(slug) >= 0;
    }

    function setChosen(slug, on) {
        page.cfg_Colours = Palettes.SLUGS.filter(s => (s === slug ? on : page.chosen(s))).join(",");
    }

    function formatSeconds(s) {
        if (s < 60) return i18n("%1 s", s);
        if (s < 3600) return i18n("%1 min", Math.round(s / 60));
        var h = Math.floor(s / 3600);
        var m = Math.round((s % 3600) / 60);
        return m === 0 ? i18n("%1 h", h) : i18n("%1 h %2 min", h, m);
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Light or dark picture:")
        model: page.appearanceChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_Appearance)
        onActivated: page.cfg_Appearance = currentValue
    }

    QQC2.TextField {
        Kirigami.FormData.label: i18n("Latitude (north):")
        text: String(page.cfg_Latitude)
        validator: DoubleValidator { bottom: -89.9; top: 89.9; decimals: 4 }
        onEditingFinished: page.cfg_Latitude = Number(text)
    }

    QQC2.TextField {
        Kirigami.FormData.label: i18n("Longitude (east):")
        text: String(page.cfg_Longitude)
        validator: DoubleValidator { bottom: -180; top: 180; decimals: 4 }
        onEditingFinished: page.cfg_Longitude = Number(text)
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Glow colour:")
        model: page.paletteChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_Palette)
        onActivated: page.cfg_Palette = currentValue
    }

    QQC2.CheckBox {
        Kirigami.FormData.label: i18n("Live colours:")
        text: i18n("The carving glows in changing colours")
        checked: page.cfg_LiveColours
        onToggled: page.cfg_LiveColours = checked
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Colour pattern:")
        enabled: page.cfg_LiveColours
        model: page.patternChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_ColourPattern)
        onActivated: page.cfg_ColourPattern = currentValue
    }

    ColumnLayout {
        Kirigami.FormData.label: i18n("Colours in the cycle:")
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
        Kirigami.FormData.label: i18n("Time per colour:")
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
        Kirigami.FormData.label: i18n("When the colours change:")
        enabled: page.cfg_LiveColours
        model: page.windowChoices
        textRole: "text"
        valueRole: "value"
        currentIndex: indexOfValue(page.cfg_ColourWindow)
        onActivated: page.cfg_ColourWindow = currentValue
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Glow strength:")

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
