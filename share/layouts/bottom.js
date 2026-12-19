// Gladsheim layout "bottom": classic KDE as islands – bottom left [launcher, workspaces, Avola
// menu, task bar], bottom right [meters, tray, show desktop], and a slim island at the top
// (hides) with the Gladsheim Center clock, the weather and the terminal table. Run by gladsheim-layout;
// @LAUNCHERS@ is replaced with the task bar's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved panel settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

// Islands (Markus 2026-12-19): floating "fit content" panels, each drawn as a pill by KDE, so
// nothing needs a guessed length. Each hides on its own (KDE has no linked hiding).
function island(location, alignment, height, hiding) {
    var p = new Panel;
    p.location = location;
    p.height = height;
    p.floating = true;
    p.lengthMode = "fit";
    p.alignment = alignment;
    p.hiding = hiding;
    return p;
}

// Bottom left: launcher, workspaces, the Avola menu (always there, no off switch) and the task bar
var panel = island("bottom", "left", @DOCK_HEIGHT@, "@DOCK_HIDING@");   // gladsheim-dock size / behaviour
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
if (hasWidget("org.gladsheim.settings")) panel.addWidget("org.gladsheim.settings");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);

// Bottom right: system meters, the tray (icons scaled to the panel height), show desktop
var corner = island("bottom", "right", @DOCK_HEIGHT@, "@DOCK_HIDING@");
if (hasWidget("org.gladsheim.meters")) corner.addWidget("org.gladsheim.meters");
addTray(corner);
corner.addWidget("org.kde.plasma.showdesktop");

// Slim top bar with the Gladsheim Center, exactly in the middle; it hides like
// a dock and slides in at the top edge (Markus 2026-12-14): the Center, the weather and the
// terminal table (Yakuake drops down from the top). Avola settings is in the Avola menu below.
// one island in the middle: the clock, KDE's weather and the terminal table
var top = island("top", "center", @BAR_HEIGHT@, "@BAR_HIDING@");   // gladsheim-dock barsize / bar
top.addWidget(clock);
// KDE's own Weather widget (kdeplasma-addons) – the place is set in its own settings
if (hasWidget("org.kde.plasma.weather")) top.addWidget("org.kde.plasma.weather");
addTerminalTable(top);      // Yakuake drops down right under it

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
