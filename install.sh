#!/usr/bin/bash
# Installs the Gladsheim KDE shell into a root (the image build runs it with /).
#   ./install.sh <root>
set -euo pipefail

ROOT=${1:?usage: install.sh <root>}
SRC=$(cd "$(dirname "$0")" && pwd)

install -Dm755 -t "${ROOT}/usr/bin" "${SRC}"/bin/*
install -Dm755 -t "${ROOT}/usr/libexec" "${SRC}"/libexec/*
install -Dm644 -t "${ROOT}/usr/share/gladsheim/layouts" "${SRC}"/share/layouts/*.js
install -Dm644 -t "${ROOT}/etc/xdg/autostart" "${SRC}"/share/autostart/*.desktop
install -Dm644 -t "${ROOT}/usr/share/applications" "${SRC}"/share/applications/*.desktop
# User services: re-colour Firefox when it creates a profile
install -Dm644 -t "${ROOT}/usr/lib/systemd/user" "${SRC}"/share/systemd-user/*
install -d "${ROOT}/usr/lib/systemd/user/default.target.wants"
ln -sf ../gladsheim-theme-apps.path "${ROOT}/usr/lib/systemd/user/default.target.wants/gladsheim-theme-apps.path"
# Copied links → JDownloader, started with every Plasma session
install -d "${ROOT}/usr/lib/systemd/user/plasma-workspace.target.wants"
ln -sf ../gladsheim-clip-to-jdownloader.service \
    "${ROOT}/usr/lib/systemd/user/plasma-workspace.target.wants/gladsheim-clip-to-jdownloader.service"
# Plasma widgets (plasmoids)
for p in "${SRC}"/plasmoid/*/; do
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/plasmoids/${id}"
    install -d "${ROOT}/usr/share/plasma/plasmoids"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/plasmoids/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/plasmoids/${id}"
done

# Wallpaper plugins (Gladsheim Desktop) – chosen by the user, never forced
for p in "${SRC}"/wallpaper/*/; do
    [[ -d ${p} ]] || continue
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/wallpapers/${id}"
    install -d "${ROOT}/usr/share/plasma/wallpapers"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/wallpapers/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/wallpapers/${id}"
done

# Plasma style "gladsheim": KDE's Breeze plus only the halo around the dock icons
for p in "${SRC}"/desktoptheme/*/; do
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/desktoptheme/${id}"
    install -d "${ROOT}/usr/share/plasma/desktoptheme"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/desktoptheme/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/desktoptheme/${id}"
done
# ...as the default Plasma style for every user
install -Dm644 "${SRC}/share/plasmarc" "${ROOT}/etc/xdg/plasmarc"

# Start-up splash after login: KDE's own (the Runes theme is out of the image for
# now, Markus 2026-12-15); our old splash package is gone
rm -f "${ROOT}/etc/xdg/ksplashrc"
rm -rf "${ROOT}/usr/share/plasma/look-and-feel/org.gladsheim.splash"

echo "Gladsheim KDE shell installed into ${ROOT}"
