#!/bin/sh
# The settings widget draws the same watch and colours as the wallpaper plugin (its round preview):
# its copies must be identical. Run: sh tests/watch-copies-test.sh
cd "$(dirname "$0")/.." || exit 1
ok=0
for f in ui/WatchFace.qml shaders/accent.frag.qsb; do
    if cmp -s "wallpaper/org.avola.desktop/contents/$f" "plasmoid/org.avola.settings/contents/$f"; then
        echo "same: $f"
    else
        echo "DIFFERENT: $f – copy wallpaper/org.avola.desktop/contents/$f to plasmoid/org.avola.settings/contents/$f"; ok=1
    fi
done
exit $ok
