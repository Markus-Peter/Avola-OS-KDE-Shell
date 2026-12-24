#!/usr/bin/bash
# Line, square and two squares for minimise, maximise and restore in apps that draw their own title bar
# (Nautilus and other GTK apps) – Markus 2026-12-24: "like I've drawn them".
#   tools/title-buttons.sh <root>     (install.sh runs it in the image build)
#
# These apps take the symbols from the icon theme, and Breeze's are links to its arrows. The icon theme stays
# KDE's Breeze; only these three symbols are ours, in Breeze and Breeze Dark, so every theme built on Breeze
# has them and nothing at run time (KDE's GTK sync, a theme change, a login) can bring the arrows back.
# Tried first and dropped: the same files in ~/.local/share/icons/breeze-dark – GTK 3 takes them, GTK 4 doesn't.
# In a running Avola, to try it: sudo bootc usr-overlay && sudo tools/title-buttons.sh /   (gone after a restart)
set -euo pipefail
ROOT=${1:?usage: title-buttons.sh <root>}
ICONS=${ROOT%/}/usr/share/icons

LINE='M3 8H13V9H3Z'
SQUARE='M3 3H13V13H3ZM4 4V12H12V4Z'
TWO='M3 5H11V13H3ZM4 6V12H10V6ZM5 3H13V11H12V4H5Z'

n=0
for theme in breeze breeze-dark; do
    text=#232629; [[ ${theme} == breeze-dark ]] && text=#fcfcfc
    # no -L: the @2x folders are links to the plain ones
    while IFS= read -r f; do
        case ${f##*/} in
            window-minimize-*) d=${LINE} ;;
            window-maximize-*) d=${SQUARE} ;;
            *)                 d=${TWO} ;;
        esac
        size=$(basename "$(dirname "${f}")")
        [[ ${size} =~ ^[0-9]+$ ]] || size=16
        rm -f "${f}"                    # a link to the arrow: never write through it
        printf '%s\n' "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"${size}\" height=\"${size}\" viewBox=\"0 0 16 16\"><!-- Avola: tools/title-buttons.sh -->" \
            "<style type=\"text/css\" id=\"current-color-scheme\">.ColorScheme-Text{color:${text}}</style>" \
            "<path class=\"ColorScheme-Text\" fill=\"currentColor\" fill-rule=\"evenodd\" d=\"${d}\"/></svg>" > "${f}"
        chmod 644 "${f}"
        n=$((n + 1))
    done < <(find "${ICONS}/${theme}" \( -name window-minimize-symbolic.svg -o -name window-maximize-symbolic.svg \
                  -o -name window-restore-symbolic.svg \) 2>/dev/null)
done
if ((n)); then echo "title-buttons: ${n} symbols in Breeze are now line / square / two squares"
else echo "::warning::title-buttons: Breeze's window symbols not found in ${ICONS} – GTK apps keep the arrows"; fi
