// Gladsheim layout "bottom": classic KDE – one panel at the bottom with launcher, workspaces,
// the Avola menu, task bar and system meters, the system tray as its own pill panel at the
// bottom right, plus a slim top bar (hides) with the Gladsheim Center clock. Run by gladsheim-layout;
// @LAUNCHERS@ is replaced with the task bar's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved panel settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

var panel = new Panel;
panel.location = "bottom";
panel.height = @DOCK_HEIGHT@;           // gladsheim-dock size (default: 2.6 grid units)
panel.hiding = "@DOCK_HIDING@";         // gladsheim-dock behaviour (default: always shown)
panel.floating = true;
// The tray gets its own pill panel at the right end (Markus 2026-12-19), so this panel ends
// before it (KDE's own "custom length"; TRAY_ROOM is generous)
var TRAY_ROOM = Math.round(panel.height * 9);
var screenWidth = screenGeometry(panel.screen).width;
panel.lengthMode = "custom";
panel.alignment = "left";
panel.maximumLength = screenWidth - TRAY_ROOM;
panel.minimumLength = screenWidth - TRAY_ROOM;
var launcher = panel.addWidget("org.kde.plasma.kickoff");
// The app launcher shows the Avola OS logo (hicolor icon "avola-os", from the image) – KDE's own
// Kickoff icon setting; gladsheim-layout fills it in only if the icon is installed
var launcherIcon = "@LAUNCHER_ICON@";
if (launcherIcon) {
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", launcherIcon);
}
var pager = panel.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
// The Avola menu right after the workspaces – always there, no off switch (Markus 2026-12-19)
if (hasWidget("org.gladsheim.settings")) panel.addWidget("org.gladsheim.settings");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
panel.addWidget("org.kde.plasma.marginsseparator");
// System meters before the tray (swapped with the terminal table, Markus 2026-12-15)
if (hasWidget("org.gladsheim.meters")) panel.addWidget("org.gladsheim.meters");
panel.addWidget("org.kde.plasma.showdesktop");

// The system tray in its own floating "fit content" panel at the bottom right – a pill
// (Markus 2026-12-19); same height and hiding as the bottom panel
var trayPanel = new Panel;
trayPanel.location = "bottom";
trayPanel.height = panel.height;
trayPanel.floating = true;
trayPanel.lengthMode = "fit";
trayPanel.alignment = "right";
trayPanel.hiding = "@DOCK_HIDING@";
addTray(trayPanel);

// Slim top bar with the Gladsheim Center, exactly in the middle; it hides like
// a dock and slides in at the top edge (Markus 2026-12-14): the Center, the weather and the
// terminal table (Yakuake drops down from the top). Avola settings is in the Avola menu below.
var top = new Panel;
top.location = "top";
top.height = @BAR_HEIGHT@;            // gladsheim-dock barsize (default 1.8 grid units)
top.floating = true;
top.hiding = "@BAR_HIDING@";             // gladsheim-dock bar (default: hidden until the top edge is touched)
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget(clock);
top.addWidget("org.kde.plasma.panelspacer");
// KDE's own Weather widget (kdeplasma-addons) – the place is set in its own settings.
// Not right next to the clock, so the clock stays exactly in the middle.
if (hasWidget("org.kde.plasma.weather")) top.addWidget("org.kde.plasma.weather");
addTerminalTable(top);      // Yakuake drops down right under it
top.addWidget("org.kde.plasma.panelspacer");

// KDE's system tray, with its icons scaled to the panel height (KDE's own "Panel icon size:
// scale with panel height", scaleIconsToFit, in the tray's inner containment)
function addTray(panel) {
    var tray = panel.addWidget("org.kde.plasma.systemtray");
    try {
        tray.currentConfigGroup = [];
        var inner = desktopById(parseInt(tray.readConfig("SystrayContainmentId")));
        if (inner) {
            inner.currentConfigGroup = ["General"];
            inner.writeConfig("scaleIconsToFit", true);
        }
    } catch (e) {
        print("tray icon scaling not set: " + e);
    }
    return tray;
}

// Terminal table: our widget (Yakuake, a new tab per type) if installed, else plain
// launcher buttons for Konsole and a Claude CLI tab
function addTerminalTable(panel) {
    if (hasWidget("org.gladsheim.terminaltable")) panel.addWidget("org.gladsheim.terminaltable");
    else addLaunchers(panel, ["file:///usr/share/applications/org.kde.konsole.desktop", "file:///usr/share/applications/gladsheim-claude-cli.desktop"]);
}

// Launcher buttons: KDE's Quicklaunch widget if installed, else one icon widget each
function addLaunchers(panel, urls) {
    var known = typeof knownWidgetTypes !== "undefined" ? knownWidgetTypes : [];
    if (known.indexOf("org.kde.plasma.quicklaunch") >= 0) {
        var q = panel.addWidget("org.kde.plasma.quicklaunch");
        q.currentConfigGroup = ["General"];
        q.writeConfig("launcherUrls", urls);
        q.writeConfig("showLauncherNames", false);
        q.writeConfig("maxSectionCount", 1);
    } else {
        urls.forEach(function (u) {
            var w = panel.addWidget("org.kde.plasma.icon");
            w.currentConfigGroup = ["General"];
            w.writeConfig("url", u);
        });
    }
}

function hasWidget(id) {
    return typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf(id) >= 0;
}
