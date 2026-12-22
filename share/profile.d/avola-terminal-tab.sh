# avola-terminal-tab – the Terminal Table's type buttons (Claude, local AI …) without a D-Bus command
# (Markus 2026-12-22): Yakuake warns once per start when a program runs a command in it over D-Bus
# (runCommandInTerminal). Instead `avola-terminal open <type>` leaves a short note in the private
# runtime folder ($XDG_RUNTIME_DIR, only you can write there) and opens the tab; the new tab's bash
# takes the note (one shell only – mv), and when it is fresh (≤ 20 s) runs that type's command once.
# The shell stays open afterwards, as before. Installed to /etc/profile.d (Fedora's bashrc reads it
# for every interactive bash); dev-install puts it into ~/.bashrc.d.
if [ -n "${BASH_VERSION:-}" ] && [ -n "${PS1:-}" ] && [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    __avola_note="${XDG_RUNTIME_DIR}/avola-terminal-tab"
    # only Yakuake's tabs: the shell's parent is Yakuake itself (Konsole windows leave the note alone)
    if [ "$(cat /proc/$PPID/comm 2>/dev/null)" = yakuake ] \
       && [ -f "${__avola_note}" ] && mv "${__avola_note}" "${__avola_note}.$$" 2>/dev/null; then
        read -r __avola_when __avola_type < "${__avola_note}.$$"
        rm -f "${__avola_note}.$$"
        if [ -n "${__avola_type}" ] && [ $(( $(date +%s) - ${__avola_when:-0} )) -le 20 ]; then
            __avola_cmd=$(avola-terminal command "${__avola_type}" 2>/dev/null)
            [ -n "${__avola_cmd}" ] && eval "${__avola_cmd}"
        fi
    fi
    unset __avola_note __avola_when __avola_type __avola_cmd
fi
