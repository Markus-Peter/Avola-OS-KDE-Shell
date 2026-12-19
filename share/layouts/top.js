// Gladsheim layout "top": three islands at the top – [launcher, workspaces, Avola menu],
// [clock] in the middle, [meters, weather, terminal buttons, tray] – and a floating dock at the
// bottom that makes room for windows. Run by gladsheim-layout through PlasmaShell.evaluateScript;
// @LAUNCHERS@ is replaced with the dock's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved dock settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

// Islands (Markus 2026-12-19): the top bar is three floating "fit content" panels – KDE draws
// each as a pill, and none needs a guessed length (a fixed reserve for the tray left a gap).
// Each hides on its own (KDE has no linked hiding); gladsheim-dock gives all top panels the
// bar's height and hiding.
function island(alignment) {
    var p = new Panel;
    p.location = "top";
    p.height = @BAR_HEIGHT@;            // gladsheim-dock barsize (default 1.8 grid units)
    p.floating = true;
    p.lengthMode = "fit";
    p.alignment = alignment;
    p.hiding = "@BAR_HIDING@";          // gladsheim-dock bar (default: always shown)
    return p;
}

// Left: launcher, workspaces and the Avola menu – always there, no off switch
// (image switcher | log out, restart, shut down | Avola settings | do not disturb, caffeine, tiling)
var left = island("left");
var launcher = left.addWidget("org.kde.plasma.kickoff");
// The app launcher shows the Avola OS logo (hicolor icon "avola-os", from the image) – KDE's own
// Kickoff icon setting; gladsheim-layout fills it in only if the icon is installed
var launcherIcon = "@LAUNCHER_ICON@";
if (launcherIcon) {
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", launcherIcon);
}
var pager = left.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
if (hasWidget("org.gladsheim.settings")) left.addWidget("org.gladsheim.settings");

// Middle: the Center clock, exactly in the middle of the screen
island("center").addWidget(clock);

// Right: system meters, KDE's weather, the terminal table (Yakuake drops down under it) and
// the system tray, its icons scaled to the bar height
var right = island("right");
if (hasWidget("org.gladsheim.meters")) right.addWidget("org.gladsheim.meters");
// KDE's own Weather widget (kdeplasma-addons) – the place is set in its own settings
if (hasWidget("org.kde.plasma.weather")) right.addWidget("org.kde.plasma.weather");
addTerminalTable(right);
addTray(right);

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
