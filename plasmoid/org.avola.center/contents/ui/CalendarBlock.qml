// Month view – Plasma's own calendar (the one the stock clock uses).
import QtQuick
import org.kde.plasma.workspace.calendar as PlasmaCalendar

PlasmaCalendar.MonthView {
    property var app
    property var card

    PlasmaCalendar.EventPluginsManager {
        id: plugins
        enabledPlugins: []      // holidays/events plugins can be switched on later
    }
    eventPluginsManager: plugins

    borderOpacity: 0.25
    today: app ? app.today : new Date()
    showWeekNumbers: false
}
