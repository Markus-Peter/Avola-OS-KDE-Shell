#!/bin/sh
# The pin (Pin.qml) has four copies: three widgets here and PLUG's widget in Linux-Apps (app-plug/).
# They must be identical. Run: sh tests/pin-copies-test.sh [path to a Linux-Apps checkout]
cd "$(dirname "$0")/.." || exit 1
ref=plasmoid/org.avola.meters/contents/ui/Pin.qml
ok=0
for f in plasmoid/org.avola.center/contents/ui/Pin.qml plasmoid/org.avola.settings/contents/ui/Pin.qml \
         ${1:+"$1/app-plug/plasmoid/org.avola.plug/contents/ui/Pin.qml"}; do
    if cmp -s "$ref" "$f"; then echo "same: $f"; else echo "DIFFERENT: $f – copy $ref there"; ok=1; fi
done
[ -n "$1" ] || echo "(PLUG's copy not checked – give the path to Linux-Apps)"
exit $ok
