#!/usr/bin/bash
# Installs the Avola KDE shell into a root (the image build runs it with /).
#   ./install.sh <root>
set -euo pipefail

ROOT=${1:?usage: install.sh <root>}
SRC=$(cd "$(dirname "$0")" && pwd)

install -Dm755 -t "${ROOT}/usr/bin" "${SRC}"/bin/*
install -Dm755 -t "${ROOT}/usr/libexec" "${SRC}"/libexec/*
install -Dm644 -t "${ROOT}/usr/share/avola/layouts" "${SRC}"/share/layouts/*.js
install -Dm644 -t "${ROOT}/etc/xdg/autostart" "${SRC}"/share/autostart/*.desktop
# Avola rename (2026-12-19): once per user, before Plasma starts, the home folder is taken over
# from the Gladsheim names (libexec/avola-rename-migrate) – Plasma sources this file at login
install -Dm644 -t "${ROOT}/etc/xdg/plasma-workspace/env" "${SRC}"/share/plasma-env/*.sh
install -Dm644 -t "${ROOT}/usr/share/applications" "${SRC}"/share/applications/*.desktop
# User services: re-colour Firefox when it creates a profile
install -Dm644 -t "${ROOT}/usr/lib/systemd/user" "${SRC}"/share/systemd-user/*
install -d "${ROOT}/usr/lib/systemd/user/default.target.wants"
ln -sf ../avola-theme-apps.path "${ROOT}/usr/lib/systemd/user/default.target.wants/avola-theme-apps.path"
# Copied links → JDownloader, started with every Plasma session
install -d "${ROOT}/usr/lib/systemd/user/plasma-workspace.target.wants"
ln -sf ../avola-clip-to-jdownloader.service \
    "${ROOT}/usr/lib/systemd/user/plasma-workspace.target.wants/avola-clip-to-jdownloader.service"
# Plasma widgets (plasmoids)
for p in "${SRC}"/plasmoid/*/; do
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/plasmoids/${id}"
    install -d "${ROOT}/usr/share/plasma/plasmoids"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/plasmoids/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/plasmoids/${id}"
done

# Wallpaper plugins (Avola Desktop) – chosen by the user, never forced
for p in "${SRC}"/wallpaper/*/; do
    [[ -d ${p} ]] || continue
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/wallpapers/${id}"
    install -d "${ROOT}/usr/share/plasma/wallpapers"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/wallpapers/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/wallpapers/${id}"
done

# Translations (po/<lang>/<domain>.po → /usr/share/locale/<lang>/LC_MESSAGES/<domain>.mo, KDE's own
# place; needs msgfmt from gettext in the build – without it Avola stays English)
"${SRC}/tools/i18n.sh" install "${ROOT}/usr/share/locale"

# Plasma style "avola": KDE's Breeze plus only the halo around the dock icons
for p in "${SRC}"/desktoptheme/*/; do
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/desktoptheme/${id}"
    install -d "${ROOT}/usr/share/plasma/desktoptheme"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/desktoptheme/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/desktoptheme/${id}"
done
# ...as the default Plasma style for every user
install -Dm644 "${SRC}/share/plasmarc" "${ROOT}/etc/xdg/plasmarc"

# GTK apps' own title bars: line and square instead of Breeze's arrows (Markus 2026-12-24)
"${SRC}/tools/title-buttons.sh" "${ROOT}"

# fastfetch: Avola's Doorway mark in the theme's colours (avola-fastfetch-logo) for everyone
# without an own ~/.config/fastfetch/config.jsonc – Markus 2026-12-21
install -Dm644 "${SRC}/share/fastfetch/config.jsonc" "${ROOT}/etc/xdg/fastfetch/config.jsonc"
# the Terminal Table's new tabs read their command from a note (no D-Bus command, no Yakuake warning)
install -Dm644 -t "${ROOT}/etc/profile.d" "${SRC}"/share/profile.d/*.sh

# Old names (before the Avola rename, 2026-12-19): small stand-ins that note the call in the
# journal (tag avola-old-name) and run the new command. Check later whether anything still
# uses them: journalctl -t avola-old-name. Remove this block once that stays empty.
for dir in bin libexec; do
    for f in "${SRC}/${dir}"/avola-*; do
        n=$(basename "${f}"); old=gladsheim-${n#avola-}
        [[ ${n} == avola-rename-migrate ]] && continue
        printf '%s\n' '#!/usr/bin/bash' \
            "# old name of /usr/${dir}/${n} (Avola rename 2026-12-19) – remove once unused" \
            "logger -t avola-old-name -- \"${old} called by \$(ps -o comm= -p \$PPID 2>/dev/null)\" 2>/dev/null || true" \
            "exec /usr/${dir}/${n} \"\$@\"" > "${ROOT}/usr/${dir}/${old}"
        chmod 755 "${ROOT}/usr/${dir}/${old}"
    done
done

# Splash after login: the image owns /etc/xdg/ksplashrc (avola-afterlogin from the themes repo,
# Markus 2026-12-19) – the shell ships none; our old splash packages are gone
rm -rf "${ROOT}/usr/share/plasma/look-and-feel/org.gladsheim.splash"

echo "Avola KDE shell installed into ${ROOT}"
