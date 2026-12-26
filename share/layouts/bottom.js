// Avola layout "bottom": classic KDE – one panel at the bottom with launcher, workspaces, the
// Avola menu, task bar, system meters, tray and show desktop, plus a slim top bar (hides) with
// the Avola Center clock, the weather and the terminal table. Run by avola-layout;
// @LAUNCHERS@ is replaced with the task bar's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved panel settings (avola-dock).
var launchers = @LAUNCHERS@;
// The Avola Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.avola.center") >= 0
    ? "org.avola.center" : "org.kde.plasma.digitalclock";

// Which screens get the bars (Markus 2026-12-25, avola-layout screens main|every): avola-layout puts
// AVOLA_BUILD (Plasma's screen numbers, 0 = the main screen) in front; with AVOLA_ADD the panels that are
// there stay and only the missing screens are added. The bars of the other screens carry avolaScreen=<n>.
var addOnly = typeof AVOLA_ADD !== "undefined" && AVOLA_ADD;
if (!addOnly) panels().forEach(function (p) { p.remove(); });
(typeof AVOLA_BUILD !== "undefined" ? AVOLA_BUILD : [0]).forEach(function (n) { buildScreen(n); });

function newPanel(n) {
    var p = new Panel;
    if (n > 0) {
        p.writeConfig("avolaScreen", String(n));
        p.screen = n;
    }
    return p;
}

var currentScreen = 0;
function buildScreen(screenNo) {
currentScreen = screenNo;
// One panel across the full bottom (Markus 2026-12-19: the islands tried in 45.20261219.2/.3
// are gone again; the tray sits inside the panel, so there is no gap before it).
var panel = newPanel(screenNo);
panel.location = "bottom";
panel.height = @DOCK_HEIGHT@;           // avola-dock size
panel.hiding = "@DOCK_HIDING@";         // avola-dock behaviour
panel.floating = false;                // full-width bars always sit on the screen edge (Markus 2026-12-23)
var launcher = panel.addWidget("org.kde.plasma.kickoff");
// The app launcher shows the Avola OS logo (hicolor icon "avola-os", from the image) – KDE's own
// Kickoff icon setting; avola-layout fills it in only if the icon is installed
var launcherIcon = "@LAUNCHER_ICON@";
if (launcherIcon) {
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", launcherIcon);
}
var pager = panel.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
// The Avola menu right after the workspaces – always there, no off switch
if (hasWidget("org.avola.settings")) panel.addWidget("org.avola.settings");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
// a dock on every screen shows the windows of its own screen (KDE's "Show only tasks from the current screen")
tasks.writeConfig("showOnlyCurrentScreen", typeof AVOLA_EVERY !== "undefined" && AVOLA_EVERY);
// open apps on every workspace, or only the current one's (avola-layout openapps; KDE's "Show only tasks from the current desktop")
tasks.writeConfig("showOnlyCurrentDesktop", typeof AVOLA_HERE !== "undefined" && AVOLA_HERE);
panel.addWidget("org.kde.plasma.marginsseparator");
// System meters before the tray, then show desktop
if (show("meters") && hasWidget("org.avola.meters")) panel.addWidget("org.avola.meters");
addTray(panel);
panel.addWidget("org.kde.plasma.showdesktop");

// Slim top bar with the Avola Center, exactly in the middle; it hides like
// a dock and slides in at the top edge (Markus 2026-12-14): the Center, the weather and the
// terminal table (Yakuake drops down from the top). Avola settings is in the Avola menu below.
var top = newPanel(screenNo);
top.location = "top";
top.height = @BAR_HEIGHT@;              // avola-dock barsize (default 1.8 grid units)
top.floating = false;                  // full-width bars always sit on the screen edge (Markus 2026-12-23)
top.hiding = "@BAR_HIDING@";            // avola-dock bar (default: hidden until the top edge is touched)
top.addWidget("org.kde.plasma.panelspacer");
if (show("clock")) top.addWidget(clock);
top.addWidget("org.kde.plasma.panelspacer");
// KDE's own Weather widget (kdeplasma-addons) – the place is set in its own settings.
// Not right next to the clock, so the clock stays exactly in the middle.
addWeather(top);
addTerminalTable(top);      // Yakuake drops down right under it
top.addWidget("org.kde.plasma.panelspacer");
}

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
    if (!show("terminals")) return;
    if (hasWidget("org.avola.terminaltable")) panel.addWidget("org.avola.terminaltable");
    else addLaunchers(panel, ["file:///usr/share/applications/org.kde.konsole.desktop", "file:///usr/share/applications/avola-claude-cli.desktop"]);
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

// Avola settings → Desktop → "In the bar" (avola-applets): weather, terminals, meters and clock can be
// switched off; avola-layout puts APPLETS and the weather's saved settings in front of this script.
function show(name) {
    // bars "each its own" (avola-layout bars own): what this screen's bar has
    var own = typeof APPLETS_SCREENS !== "undefined" ? APPLETS_SCREENS[String(currentScreen)] : null;
    if (own && own[name] !== undefined) return own[name] !== false;
    return typeof APPLETS === "undefined" || APPLETS[name] !== false;
}
function addWeather(panel) {
    if (!show("weather") || !hasWidget("org.kde.plasma.weather")) return;
    var w = panel.addWidget("org.kde.plasma.weather");
    if (typeof WEATHER_CONFIG !== "undefined" && WEATHER_CONFIG.keys) {
        restoreConfig(w, WEATHER_CONFIG, []);
        w.reloadConfig();
    }
}
function restoreConfig(w, o, path) {
    w.currentConfigGroup = path;
    for (var k in o.keys) w.writeConfig(k, o.keys[k]);
    for (var g in o.groups) restoreConfig(w, o.groups[g], path.concat([g]));
}
