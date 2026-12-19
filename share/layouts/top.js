// Gladsheim layout "top": a slim bar at the top (launcher, workspaces, clock
// in the middle, tray) and a floating dock at the bottom that makes room for
// windows. Run by gladsheim-layout through PlasmaShell.evaluateScript;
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
// Gladsheim Settings left of the centre, the Center clock in the middle, the terminal table
// right of it; the gaps beside the clock may differ (Markus 2026-12-14).
bar.addWidget("org.kde.plasma.panelspacer");
if (hasWidget("org.gladsheim.settings")) bar.addWidget("org.gladsheim.settings");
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
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");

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

// Boot table (bottom-left corner, Markus 2026-12-14): opens the Bootc Image Switcher on
// the left half. Its own small panel at the bottom left, with the dock's hiding.
if (hasWidget("org.gladsheim.boottable")) {
    var boot = new Panel;
    boot.location = "bottom";
    boot.height = @DOCK_HEIGHT@;
    boot.floating = true;
    boot.lengthMode = "fit";
    boot.alignment = "left";
    boot.hiding = "@DOCK_HIDING@";
    boot.addWidget("org.gladsheim.boottable");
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
