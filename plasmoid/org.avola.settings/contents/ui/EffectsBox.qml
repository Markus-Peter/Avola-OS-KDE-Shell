// Window effects – Avola settings → Desktop → Effects (Markus 2026-12-20, option B; preview "Effects preview").
// KDE's own effects (Wobbly Windows, Magic Lamp, Squash, Fade, Scale, Glide, Fall Apart) and the Burn My
// Windows effects the image brings (TV, Glitch, Fire …), all KDE window-manager effects, switched by
// `avola-effects` (KDE first: it only switches KDE's settings). Off = KDE's defaults and the group
// collapses; rows that don't apply collapse too (Wobbliness without Wobbly, the opening choices with
// "Same as closing"). Pills follow Roundness, sliders are the menu's sleek ones.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: ef
    property var panel
    property var s: ({ on: false, move: "wobbly", wobble: 2, minimize: "lamp", close: "tv", open: "same",
                       tint: "accent", speed: 2, speedNames: [], kde: [], bmw: [], ownOpen: true, canShow: true })
    property bool more: false              // all Burn My Windows effects, not only the first seven
    readonly property var bmwShown: more ? (s.bmw || []) : (s.bmw || []).slice(0, 7)
    Layout.fillWidth: true
    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    function refresh() {
        panel.app.exec.run("avola-effects status", (code, out) => {
            try { ef.s = JSON.parse(out); } catch (e) {}
        });
    }
    function set(kv) { panel.act("avola-effects set " + kv); }

    component Chips: Flow {
        id: ch
        property var items: []            // [[id, name], …]
        property string value: ""
        signal picked(string v)
        Layout.fillWidth: true
        spacing: 3
        Repeater {
            model: ch.items
            PillButton {
                required property var modelData
                text: modelData[1]
                font: Kirigami.Theme.smallFont
                accent: ch.value === modelData[0]
                enabled: !ef.panel.busy
                onClicked: ch.picked(modelData[0])
            }
        }
    }
    component Group: PlasmaComponents.Label {
        font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.85
        opacity: 0.55
        Layout.fillWidth: true
    }

    // KWin turns its animation effects off without 3D acceleration (VM 2026-12-20): say so, grey the
    // choices – they would do nothing (the settings stay, for a computer that can show them)
    PlasmaComponents.Label {
        visible: ef.s.canShow === false
        Layout.fillWidth: true
        text: i18n("This computer's graphics can't show window effects (no 3D acceleration – e.g. a virtual machine). KDE keeps them switched off.")
        font: Kirigami.Theme.smallFont
        opacity: 0.75
        wrapMode: Text.WordWrap
    }
    Field { label: i18n("Effects")
        enabled: ef.s.canShow !== false
        opacity: enabled ? 1 : 0.5
        Seg {
            Layout.fillWidth: true
            options: [["off", i18n("Off")], ["on", i18n("On")]]
            value: ef.s.on ? "on" : "off"
            onPicked: (v) => ef.panel.act("avola-effects " + v)
        }
    }

    // ---- everything else only while effects are on (Markus 2026-12-20: off = collapsed) ----
    ColumnLayout {
        visible: !!ef.s.on
        enabled: ef.s.canShow !== false
        opacity: enabled ? 1 : 0.5
        Layout.fillWidth: true
        spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

        Field { label: i18n("Moving windows")
            Seg {
                Layout.fillWidth: true
                options: [["still", i18n("Still")], ["wobbly", i18n("Wobbly")]]
                value: ef.s.move
                onPicked: (v) => ef.set("move=" + v)
            }
        }
        Field { label: i18n("Wobbliness")
            visible: ef.s.move === "wobbly"
            Sleek {
                id: wob
                Layout.fillWidth: true
                from: 0; to: 4; step: 1
                value: ef.s.wobble
                onPressedChanged: if (!pressed) ef.set("wobble=" + v)
            }
            PlasmaComponents.Label { text: [i18n("Less"), i18n("A little"), i18n("Medium"), i18n("More"), i18n("Most")][wob.v]; font: Kirigami.Theme.smallFont }
        }
        Field { label: i18n("Minimize")
            Seg {
                Layout.fillWidth: true
                options: [["plain", i18n("Plain")], ["lamp", i18n("Magic Lamp")], ["squash", i18n("Squash")]]
                value: ef.s.minimize
                onPicked: (v) => ef.set("minimize=" + v)
            }
        }
        Field { label: i18n("Closing")
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Group { text: i18n("KDE") }
                Chips { items: ef.s.kde || []; value: ef.s.close; onPicked: (v) => ef.set("close=" + v) }
                Group { text: i18n("Burn My Windows"); visible: (ef.s.bmw || []).length > 0 }
                Chips {
                    visible: (ef.s.bmw || []).length > 0
                    items: ef.bmwShown.concat((ef.s.bmw || []).length > 7 ? [["__more", ef.more ? i18n("Fewer") : i18n("More…")]] : [])
                    value: ef.s.close
                    onPicked: (v) => { if (v === "__more") ef.more = !ef.more; else ef.set("close=" + v); }
                }
            }
        }
        // its own opening effect: only with a Burn My Windows (or Fall Apart) closing effect – KDE's other
        // open/close effects always do both
        Field { label: i18n("Opening")
            visible: !!ef.s.ownOpen && (ef.s.bmw || []).length > 0
            Seg {
                Layout.fillWidth: true
                options: [["same", i18n("Same as closing")], ["own", i18n("Its own")]]
                value: ef.s.open === "same" ? "same" : "own"
                onPicked: (v) => ef.set("open=" + (v === "same" ? "same" : "plain"))
            }
        }
        Field { label: " "
            visible: !!ef.s.ownOpen && ef.s.open !== "same" && (ef.s.bmw || []).length > 0
            Chips {
                items: [["plain", i18n("Plain")]].concat(ef.s.bmw || [])
                value: ef.s.open
                onPicked: (v) => ef.set("open=" + v)
            }
        }
        Field { label: i18n("Effect colour")
            visible: (ef.s.bmw || []).length > 0
            Seg {
                Layout.fillWidth: true
                options: [["accent", i18n("Accent colour")], ["own", i18n("The effect's own")]]
                value: ef.s.tint
                onPicked: (v) => ef.set("tint=" + v)
            }
        }
        // KDE's own animation speed (System Settings → Animation speed) – every animation of the desktop
        Field { label: i18n("Speed")
            Sleek {
                id: spd
                Layout.fillWidth: true
                from: 0; to: 5; step: 1
                value: ef.s.speed
                onPressedChanged: if (!pressed) ef.set("speed=" + v)
            }
            PlasmaComponents.Label { text: (ef.s.speedNames || [])[spd.v] || ""; font: Kirigami.Theme.smallFont }
        }
    }
}
