#!/usr/bin/bash
# Puts PLUG's page into the "Welcome to Avola" tour – only where PLUG itself is installed (Markus 2026-12-24:
# "together with PLUG, not before").
#   tools/welcome-plug.sh <root>     (the image build runs it after the tour and PLUG are in the image)
# Without PLUG it does nothing. Running it twice changes nothing.
set -euo pipefail
ROOT=${1:?usage: welcome-plug.sh <root>}; ROOT=${ROOT%/}
SRC=$(cd "$(dirname "$0")/.." && pwd)/share/welcome/plug
TOUR=${ROOT}/usr/share/applications/org.avola.welcome.desktop

if [[ ! -x ${ROOT}/usr/bin/app-plug ]]; then echo "welcome-plug: no PLUG here – its page stays out"; exit 0; fi
[[ -f ${TOUR} ]] || { echo "::error::welcome-plug: PLUG is here, but the tour isn't (${TOUR})"; exit 1; }
install -Dm644 -t "${ROOT}/usr/share/plasma/plasma-welcome/extra-pages" "${SRC}"/pages/*.qml
install -Dm644 -t "${ROOT}/usr/share/avola/welcome/images" "${SRC}"/images/*.svg
grep -q '08-PLUG' "${TOUR}" || sed -i 's/^\(Exec=.*07-PULSE\)/\1,08-PLUG/' "${TOUR}"
grep -q '^Exec=.*,08-PLUG' "${TOUR}" || { echo "::error::welcome-plug: the page isn't in the tour's list"; exit 1; }
echo "welcome-plug: PLUG's page is in the tour"
