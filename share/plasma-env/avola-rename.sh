# Avola OS: once per user, before Plasma starts – takes the home folder over from the old
# Gladsheim names (panels, folders, profiles). See /usr/libexec/avola-rename-migrate.
[ -e "${XDG_STATE_HOME:-$HOME/.local/state}/avola/renamed.done" ] || \
    /usr/libexec/avola-rename-migrate >/dev/null 2>&1 || true
