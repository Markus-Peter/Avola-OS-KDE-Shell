#!/usr/bin/bash
# Avola's window frame: KDE's Breeze frame with line, square, two squares and cross in soft circles (Markus 2026-12-26: "like
# Claude has them"). KDE has no setting for these symbols – they are drawn in Breeze's code. Everything else (shadow,
# corners, borders, colours, KDE's settings) is Breeze's own code, unchanged. KDE's Breeze stays installed beside it.
#   window-frame/build.sh <breeze source folder> <destination root> [extra cmake arguments]
# The source must have the version of the installed Plasma. Ends with an error when the change no longer fits – the image
# build then goes on with KDE's Breeze (KWin falls back to it by itself, too).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
BREEZE=$(cd "${1:?usage: build.sh <breeze source> <root>}" && pwd); ROOT=${2:?usage: build.sh <breeze source> <root>}; shift 2
work=$(mktemp -d)
cp -a "${BREEZE}/kdecoration" "${BREEZE}/libbreezecommon" "${work}/"
patch -d "${work}" -p1 --no-backup-if-mismatch < "${HERE}/buttons.patch"
cp "${HERE}/avola.json" "${work}/kdecoration/breeze.json"
cmake -S "${HERE}" -B "${work}/build" -DBREEZE_SRC="${work}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr "$@"
cmake --build "${work}/build" -j "$(nproc)"
DESTDIR=${ROOT} cmake --install "${work}/build" --strip
echo "window-frame: built from ${BREEZE}, work folder ${work}"
