#!/bin/bash
# Avola's translations (Markus 2026-12-23) – KDE first: every visible text goes through KDE's own
# translation system, and Avola follows the language set in KDE's System Settings (no switch of its own;
# anything not translated shows in English).
#   QML in widgets / the wallpaper: i18n("…"), i18nc("context", "…"), i18np("one", "%1 many", n)
#   Translation domain per package = Plasma's own: plasma_applet_<id>, plasma_wallpaper_<id>
#   The commands (bin/, libexec/): domain avola-shell – Python _t("… {name} …").format(…), bash t "…" / tf "… %s …"
#   Files: po/<domain>.pot (template, made here) and po/<lang>/<domain>.po (the translations)
#
#   tools/i18n.sh extract     make the templates from the code (needs xgettext)
#   tools/i18n.sh update      bring every po/<lang>/*.po up to date with its template (msgmerge)
#   tools/i18n.sh check       msgfmt --check every .po, show how much is translated
#   tools/i18n.sh install <locale dir>   compile .po → <dir>/<lang>/LC_MESSAGES/<domain>.mo
#                                         (install.sh: /usr/share/locale; dev-install.sh: ~/.local/share/locale)
set -euo pipefail
SRC=$(cd "$(dirname "$0")/.." && pwd)
PO=${SRC}/po
KEYS=(-ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 -kxi18n:1 -kxi18nc:1c,2)

domains() { # <domain> <dir>
    local d
    for d in "${SRC}"/plasmoid/*/; do echo "plasma_applet_$(basename "${d}") ${d}"; done
    for d in "${SRC}"/wallpaper/*/; do echo "plasma_wallpaper_$(basename "${d}") ${d}"; done
}

case ${1:-} in
    extract)
        mkdir -p "${PO}"
        cd "${SRC}"              # file names in the templates relative to the repo
        domains | while read -r dom dir; do
            mapfile -t files < <(find "${dir#"${SRC}"/}" -name '*.qml' -o -name '*.js' | sort)
            ((${#files[@]})) || continue
            xgettext --from-code=UTF-8 -L JavaScript --keyword= "${KEYS[@]}" --add-comments=i18n \
                --package-name="Avola OS KDE shell" --msgid-bugs-address="https://github.com/Markus-Peter/Avola-OS-KDE-Shell" \
                -o "${PO}/${dom}.pot.new" "${files[@]}" 2>/dev/null || true
            # KDE's i18n uses %1 %2 …, not JavaScript's printf – check them as KDE format strings
            [[ -s ${PO}/${dom}.pot.new ]] && sed -i 's/\bjavascript-format\b/kde-format/' "${PO}/${dom}.pot.new"
            if [[ -s ${PO}/${dom}.pot.new ]]; then mv "${PO}/${dom}.pot.new" "${PO}/${dom}.pot"; echo "${dom}: $(($(grep -c '^msgid "' "${PO}/${dom}.pot") - 1)) texts"
            else rm -f "${PO}/${dom}.pot.new"; fi
        done
        # the commands' messages (bin/, libexec/): domain avola-shell – Python _t("…{name}…") and bash
        # t "…" / tf "…%s…" (printf: a literal % is written %%)
        mapfile -t py < <(grep -l '^#!.*python' bin/* libexec/* 2>/dev/null | sort)
        mapfile -t sh < <(grep -l '^#!.*\(bash\|/sh\)' bin/* libexec/* 2>/dev/null | sort)
        xgettext --from-code=UTF-8 -L Python --keyword= -k_t -kN_ --package-name="Avola OS KDE shell" -o "${PO}/avola-shell.py.pot" "${py[@]}" 2>/dev/null || true
        xgettext --from-code=UTF-8 -L Shell --keyword= -kt -ktf --package-name="Avola OS KDE shell" -o "${PO}/avola-shell.sh.pot" "${sh[@]}" 2>/dev/null || true
        # the "Welcome to Avola" tour (share/welcome/pages): i18nd("avola-shell", "…") – same domain
        xgettext --from-code=UTF-8 -L JavaScript --keyword= -ki18nd:2 --package-name="Avola OS KDE shell" -o "${PO}/avola-shell.welcome.pot" share/welcome/pages/*.qml share/welcome/plug/pages/*.qml
        msgcat --use-first "${PO}"/avola-shell.*.pot -o "${PO}/avola-shell.pot" 2>/dev/null
        rm -f "${PO}"/avola-shell.*.pot
        sed -i 's/\bjavascript-format\b/kde-format/' "${PO}/avola-shell.pot"
        echo "avola-shell: $(($(grep -c '^msgid "' "${PO}/avola-shell.pot") - 1)) texts"
        ;;
    update)
        for po in "${PO}"/*/*.po; do
            [[ -e ${po} ]] || continue
            pot=${PO}/$(basename "${po%.po}").pot
            [[ -e ${pot} ]] && msgmerge --quiet --update --backup=none "${po}" "${pot}"
        done
        ;;
    check)
        for po in "${PO}"/*/*.po; do
            [[ -e ${po} ]] || continue
            echo -n "$(basename "$(dirname "${po}")") $(basename "${po%.po}"): "
            msgfmt --check --statistics -o /dev/null "${po}" 2>&1
        done
        ;;
    install)
        dest=${2:?usage: tools/i18n.sh install <locale dir>}
        if ! command -v msgfmt >/dev/null; then echo "i18n: msgfmt (gettext) missing – translations not installed" >&2; exit 0; fi
        for po in "${PO}"/*/*.po; do
            [[ -e ${po} ]] || continue
            lang=$(basename "$(dirname "${po}")")
            install -d "${dest}/${lang}/LC_MESSAGES"
            msgfmt -o "${dest}/${lang}/LC_MESSAGES/$(basename "${po%.po}").mo" "${po}"
        done
        ;;
    *) sed -n '2,15p' "$0"; exit 1 ;;
esac
