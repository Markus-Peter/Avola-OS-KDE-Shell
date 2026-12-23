#!/usr/bin/bash
# Try this repo on a running Avola system WITHOUT building an image.
# Installs into your home folder only (the image's copies under /usr stay
# untouched) and reloads the top layout:
#
#   ./dev-install.sh           widgets → ~/.local/share/plasma/plasmoids
#                              commands → ~/.local/bin (they win over /usr/bin)
#                              layouts  → ~/.local/share/avola/layouts
#                              wallpaper→ ~/.local/share/plasma/wallpapers (Avola Desktop)
#   ./dev-install.sh --remove  takes all of that out again, back to the image's versions
#
# Remove it again once the image contains the same version – otherwise the
# copies in your home folder keep shadowing newer ones from later images.
set -euo pipefail

SRC=$(cd "$(dirname "$0")" && pwd)
DATA=${XDG_DATA_HOME:-$HOME/.local/share}
BIN=$HOME/.local/bin
LIST=${XDG_STATE_HOME:-$HOME/.local/state}/avola/dev-install.files

remove() {
    if [[ -f ${LIST} ]]; then
        while read -r f; do rm -rf -- "${f}"; done < "${LIST}"
        rm -f "${LIST}"
        echo "Removed the dev copies."
    else
        echo "Nothing installed by dev-install.sh."
    fi
}

reload() {
    if busctl --user status org.kde.plasmashell >/dev/null 2>&1; then
        hash -r
        avola-layout "$(avola-layout status 2>/dev/null | grep -xE 'top|bottom' || echo top)"
    else
        echo "Plasma is not running – log in to Plasma and run: avola-layout top"
    fi
}

if [[ ${1:-} == --remove ]]; then
    remove
    reload
    exit 0
fi

remove >/dev/null
mkdir -p "$(dirname "${LIST}")" "${BIN}" "${DATA}/plasma/plasmoids" "${DATA}/avola/layouts"
: > "${LIST}"

for f in "${SRC}"/bin/*; do
    install -m755 "${f}" "${BIN}/"
    echo "${BIN}/$(basename "${f}")" >> "${LIST}"
done
mkdir -p "${HOME}/.local/libexec"
for f in "${SRC}"/libexec/*; do
    install -m755 "${f}" "${HOME}/.local/libexec/"
    echo "${HOME}/.local/libexec/$(basename "${f}")" >> "${LIST}"
done
# user services: a copy pointing at the dev helpers (wins over /usr/lib/systemd/user)
mkdir -p "${HOME}/.config/systemd/user"
for f in "${SRC}"/share/systemd-user/avola-folder-icons.service; do
    sed "s#/usr/libexec/#${HOME}/.local/libexec/#; s#/usr/bin/#${BIN}/#" "${f}" \
        > "${HOME}/.config/systemd/user/$(basename "${f}")"
    echo "${HOME}/.config/systemd/user/$(basename "${f}")" >> "${LIST}"
done
systemctl --user daemon-reload 2>/dev/null || true

for p in "${SRC}"/plasmoid/*/; do
    id=$(basename "${p}")
    rm -rf "${DATA}/plasma/plasmoids/${id}"
    cp -r "${p%/}" "${DATA}/plasma/plasmoids/${id}"
    echo "${DATA}/plasma/plasmoids/${id}" >> "${LIST}"
done
# Translations → ~/.local/share/locale (KDE looks there too); each .mo listed for --remove
T=$(mktemp -d)
"${SRC}/tools/i18n.sh" install "${T}"
while read -r mo; do
    rel=${mo#"${T}"/}
    install -Dm644 "${mo}" "${DATA}/locale/${rel}"
    echo "${DATA}/locale/${rel}" >> "${LIST}"
done < <(find "${T}" -name '*.mo')
rm -rf "${T}"
mkdir -p "${DATA}/plasma/wallpapers"
for p in "${SRC}"/wallpaper/*/; do
    [[ -d ${p} ]] || continue
    id=$(basename "${p}")
    rm -rf "${DATA}/plasma/wallpapers/${id}"
    cp -r "${p%/}" "${DATA}/plasma/wallpapers/${id}"
    echo "${DATA}/plasma/wallpapers/${id}" >> "${LIST}"
done
# fastfetch (the image puts it into /etc/xdg): here as your own config, but only when you have none
FFC=${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config.jsonc
if [[ ! -e ${FFC} ]]; then
    install -Dm644 "${SRC}/share/fastfetch/config.jsonc" "${FFC}"
    echo "${FFC}" >> "${LIST}"
fi
# the Terminal Table's tab note (the image puts it into /etc/profile.d) – ~/.bashrc.d, which Fedora's
# ~/.bashrc reads
install -Dm644 "${SRC}/share/profile.d/avola-terminal-tab.sh" "$HOME/.bashrc.d/avola-terminal-tab.sh"
echo "$HOME/.bashrc.d/avola-terminal-tab.sh" >> "${LIST}"
for f in "${SRC}"/share/layouts/*.js; do
    install -m644 "${f}" "${DATA}/avola/layouts/"
    echo "${DATA}/avola/layouts/$(basename "${f}")" >> "${LIST}"
done
echo "${DATA}/avola/layouts" >> "${LIST}"

export PATH="${BIN}:${PATH}"
echo "Installed from $(git -C "${SRC}" log -1 --format='%h %s' 2>/dev/null || echo "${SRC}")"
reload
