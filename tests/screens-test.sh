#!/usr/bin/bash
# Bars on several screens, tested with a stand-in for Plasma (needs node): build, unplug, log in with one screen, change sizes, plug
# in again, each bar its own. Fails when a script touches the size or place of an unplugged screen's panel – that crashes the real
# Plasma (KDE bug 529480; Markus's laptop, 2026-12-26).   bash tests/screens-test.sh
set -u
cd "$(dirname "$0")/.." || exit 1
export FAKE_PLASMA; FAKE_PLASMA=$(mktemp -d)
export HOME=${FAKE_PLASMA}/home AVOLA_LAYOUTS=${PWD}/share/layouts PYTHONDONTWRITEBYTECODE=1 LANG=C LC_ALL=C.UTF-8
unset XDG_STATE_HOME XDG_CONFIG_HOME XDG_DATA_HOME
mkdir -p "${HOME}" "${FAKE_PLASMA}/bin"
cat > "${FAKE_PLASMA}/bin/busctl" <<EOF
#!/usr/bin/bash
[[ \$* == *evaluateScript* ]] || exit 0
exec node "${PWD}/tests/fake-plasma/plasma.js" "\${@: -1}"
EOF
for c in kwriteconfig6 systemctl kquitapp6 plasmashell setsid sleep avola-glow; do printf '#!/bin/sh\nexit 0\n' > "${FAKE_PLASMA}/bin/${c}"; done
printf '#!/bin/sh\necho 1\n' > "${FAKE_PLASMA}/bin/kreadconfig6"
chmod +x "${FAKE_PLASMA}"/bin/*
export PATH=${FAKE_PLASMA}/bin:${PWD}/bin:${PATH}
fail=0
show() { node tests/fake-plasma/show.js; }
check() { # <what> <expected count> <grep pattern>
    local n; n=$(show | grep -cE -- "$3")
    if [[ ${n} == "$2" ]]; then echo "ok    $1"; else echo "FAIL  $1: ${n} instead of $2 (${3})"; show; fail=1; fi
}
nocrash() { if [[ -s ${FAKE_PLASMA}/crashes ]]; then echo "FAIL  $1: Plasma would have crashed:"; cat "${FAKE_PLASMA}/crashes"; : > "${FAKE_PLASMA}/crashes"; fail=1; else echo "ok    $1: no crash"; fi; }
login() { avola-dock edge apply; avola-layout sync; avola-dock nudge; avola-sidepanels apply; } >/dev/null 2>&1
pins() { node -e 'const f=process.env.FAKE_PLASMA+"/state.json",fs=require("fs"),S=JSON.parse(fs.readFileSync(f));for(const p of S.panels)for(const w of p.w)if(/icontasks/.test(w.type)&&p.a.screen==process.argv[1])w.c.g.General.k.launchers=process.argv.slice(2);fs.writeFileSync(f,JSON.stringify(S))' "$@"; }

export SCR=2
avola-layout top >/dev/null; avola-sidepanels on 3 >/dev/null 2>&1; pins 0 a b
avola-layout screens every >/dev/null
check "bars on both screens" 2 "^screen [01] +top"
check "docks with the pinned apps" 2 'icontasks \["a","b"\]'
nocrash "every screen"
export SCR=1
login; nocrash "unplugged, then a login"
avola-dock size 60 >/dev/null; avola-dock barsize 40 >/dev/null; avola-dock behaviour always >/dev/null
avola-dock buttons size 80 >/dev/null; avola-dock edge attach >/dev/null; avola-dock edge float >/dev/null
avola-applets clock off >/dev/null; avola-applets clock on >/dev/null
nocrash "unplugged: sizes, visibility, position, switches"
export SCR=2
login; nocrash "plugged in again"
check "the bars' height after plugging in" 2 "top h40"
check "the docks' height after plugging in" 2 "bottom h60"
check "the second bar's length" 1 "^screen 1 +top h40 max1408"
check "floating docks" 2 "bottom h60 .*floating"
avola-layout bars own >/dev/null; avola-applets meters off --screen 1 >/dev/null; pins 1 z
export SCR=1; login; export SCR=2; login; nocrash "each its own: unplugged and back"
check "own bar kept" 1 "^screen 1 +top .*center _ weather"
check "own pins kept" 1 'icontasks \["z"\]'
# open apps in the dock (KDE's showOnlyCurrentDesktop), changed while the second screen is unplugged
status() { if [[ $(avola-layout openapps status) == "$2" ]]; then echo "ok    $1"; else echo "FAIL  $1: not $2"; fail=1; fi; }
raw() { node -e 'const f=process.env.FAKE_PLASMA+"/state.json",fs=require("fs"),S=JSON.parse(fs.readFileSync(f));for(const p of S.panels)for(const w of p.w)if(/icontasks/.test(w.type)&&!p.c.k.avolaSide){const k=w.c.g.General.k;if(process.argv[1]==="unset")delete k.showOnlyCurrentDesktop;else k.showOnlyCurrentDesktop=process.argv[1]==="here"}fs.writeFileSync(f,JSON.stringify(S))' "$1"; }
check "open apps: all workspaces from the start, both docks" 2 "^screen [01] +bottom .*open=all"
export SCR=1; avola-layout openapps here >/dev/null; status "open apps: this workspace" here
nocrash "open apps switched while unplugged"
export SCR=2; login; nocrash "open apps: plugged in again"
check "open apps: this workspace on both docks" 2 "^screen [01] +bottom .*open=here"
export SCR=1; login; avola-layout openapps all >/dev/null; login; export SCR=2; login; nocrash "open apps back to all while unplugged"
check "open apps: all workspaces on both docks" 2 "^screen [01] +bottom .*open=all"
raw here; avola-layout openapps login; login
status "open apps: changed in KDE's own settings, it stays" here
rm "${HOME}/.local/state/avola/openapps"; raw unset; export SCR=1; avola-layout openapps login; nocrash "open apps: first login after the update, unplugged"
check "open apps: old docks get the default" 2 "^screen [01] +bottom .*open=all"
avola-layout openapps here >/dev/null; export SCR=2; avola-layout screens main >/dev/null; avola-layout screens every >/dev/null
check "open apps: a new screen's dock follows" 2 "^screen [01] +bottom .*open=here"
avola-layout top >/dev/null; check "open apps: kept when the bars are rebuilt" 2 "^screen [01] +bottom .*open=here"
avola-layout bottom >/dev/null; check "open apps: kept with the bottom panel" 2 "icontasks .*open=here"
nocrash "open apps: new screen and rebuild"; avola-layout top >/dev/null
check "side panels stay as they are" 0 "side.*open=here"
export SCR=1; avola-layout screens main >/dev/null; login; nocrash "back to the main screen while unplugged"
check "only the main screen's bars" 0 "^screen 1"
exit "${fail}"
