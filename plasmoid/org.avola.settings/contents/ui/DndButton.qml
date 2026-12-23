// Do not disturb – the same switch as in Plasma's notification tray, through Plasma's own
// notification settings (on "for a year", like the tray's button, until switched off).
// Moved from Avola Center into the Avola menu (Markus 2026-12-19).
import QtQuick
import org.kde.notificationmanager as NotificationManager

MenuButton {
    id: dnd

    NotificationManager.Settings {
        id: settings
        live: true
    }

    property date tick: new Date()
    Timer { interval: 5000; running: true; repeat: true; onTriggered: dnd.tick = new Date() }

    readonly property bool inhibited: {
        const until = settings.notificationsInhibitedUntil;
        return !!until && !isNaN(until.getTime()) && until > dnd.tick;
    }

    glyph: inhibited ? "bell-off" : "bell"
    on: inhibited
    tip: inhibited ? i18n("Do not disturb is on – notifications are hidden") : i18n("Do not disturb")

    onClicked: {
        if (inhibited) {
            settings.notificationsInhibitedUntil = undefined;
            settings.revokeApplicationInhibitions();
        } else {
            const d = new Date();
            d.setFullYear(d.getFullYear() + 1);
            settings.notificationsInhibitedUntil = d;
        }
        settings.save();
        dnd.tick = new Date();
    }
}
