// Gladsheim layout "top": a slim bar at the top (launcher, workspaces, the Avola menu, clock
// in the middle, meters, weather, terminal buttons), the system tray as its own pill panel at
// the right end, and a floating dock at the bottom that makes room for windows. Run by gladsheim-layout through PlasmaShell.evaluateScript;
// @LAUNCHERS@ is replaced with the dock's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved dock settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

var bar = new Panel;
bar.location = "top";
bar.height = @BAR_HEIGHT@;            // gladsheim-dock barsize (default 1.8 grid units)
bar.floating = true;
// The tray gets its own pill panel at the right end (Markus 2026-12-19), so the bar ends
// before it: KDE's own "custom length" setting. TRAY_ROOM is generous; Plasma has no "fill
// up to the next panel".
var TRAY_ROOM = Math.round(bar.height * 9);
var screenWidth = screenGeometry(bar.screen).width;
bar.lengthMode = "custom";
bar.alignment = "left";
bar.maximumLength = screenWidth - TRAY_ROOM;
bar.minimumLength = screenWidth - TRAY_ROOM;
var launcher = bar.addWidget("org.kde.plasma.kickoff");
// The app launcher shows the Avola OS logo (hicolor icon "avola-os", from the image) – KDE's own
// Kickoff icon setting; gladsheim-layout fills it in only if the icon is installed
var launcherIcon = "@LAUNCHER_ICON@";
if (launcherIcon) {
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", launcherIcon);
}
var pager = bar.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
bar.hiding = "@BAR_HIDING@";             // gladsheim-dock bar (default: always shown)
// The Avola menu right after the workspaces – always there, no off switch (Markus 2026-12-19):
// image switcher | log out, restart, shut down | Avola settings | do not disturb, caffeine, tiling
if (hasWidget("org.gladsheim.settings")) bar.addWidget("org.gladsheim.settings");
// The Center clock in the middle; the gaps beside it may differ (Markus 2026-12-14)
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget(clock);
bar.addWidget("org.kde.plasma.panelspacer");
// System meters right of the clock, before the weather (Markus 2026-12-17: "the meters up
// there" – they were in their own corner panel at the bottom right); its panel drops down.
if (hasWidget("org.gladsheim.meters")) bar.addWidget("org.gladsheim.meters");
// Terminal table right of the centre, so Yakuake drops down right under it (swapped with
// the system meters, Markus 2026-12-15)
// KDE's own Weather widget (kdeplasma-addons) – the place is set in its own settings.
// Not right next to the clock, so the clock stays exactly in the middle.
if (hasWidget("org.kde.plasma.weather")) bar.addWidget("org.kde.plasma.weather");
addTerminalTable(bar);

// The system tray in its own floating "fit content" panel at the right end – KDE draws such a
// panel as a pill (Markus 2026-12-19). Same height and hiding as the bar (gladsheim-dock
// applies the bar's settings to every top panel).
var trayPanel = new Panel;
trayPanel.location = "top";
trayPanel.height = bar.height;
trayPanel.floating = true;
trayPanel.lengthMode = "fit";
trayPanel.alignment = "right";
trayPanel.hiding = "@BAR_HIDING@";
addTray(trayPanel);

var dock = new Panel;
dock.location = "bottom";
dock.height = @DOCK_HEIGHT@;            // gladsheim-dock size (default: as high as the bar)
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "@DOCK_HIDING@";          // gladsheim-dock behaviour (default: dodgewindows)
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);

// (The image switcher is part of the Avola menu since 2026-12-19 – no bottom-left panel.)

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


// KDE's system tray, with its icons scaled to the panel height (KDE's own "Panel icon size:
// scale with panel height", scaleIconsToFit) so they grow with the Bar height slider. The
// setting lives in the tray's inner containment.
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

function hasWidget(id) {
    return typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf(id) >= 0;
}
