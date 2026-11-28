#!/bin/sh

# Keep the system awake by holding a systemd sleep/idle inhibitor.
runtime_dir=${XDG_RUNTIME_DIR:-/tmp}
state_dir="$runtime_dir/waybar-coffee-mode"
pid_file="$state_dir/inhibitor.pid"

is_active() {
    [ -r "$pid_file" ] || return 1
    pid=$(cat "$pid_file")
    kill -0 "$pid" 2>/dev/null
}

clear_state() {
    rm -f "$pid_file"
    rmdir "$state_dir" 2>/dev/null || true
}

enable() {
    mkdir -p "$state_dir"
    systemd-inhibit \
        --what=idle:sleep \
        --mode=block \
        --who='Waybar Coffee Mode' \
        --why='Coffee mode is keeping the computer awake' \
        sleep infinity >/dev/null 2>&1 &
    echo "$!" >"$pid_file"
    dunstify -a 'Coffee mode' -u normal 'Coffee mode enabled' 'Automatic suspend is blocked.'
}

disable() {
    if is_active; then
        kill "$(cat "$pid_file")" 2>/dev/null || true
    fi
    clear_state
    dunstify -a 'Coffee mode' -u normal 'Coffee mode disabled' 'Automatic suspend is enabled.'
}

case "$1" in
    --toggle)
        if is_active; then
            disable
        else
            clear_state
            enable
        fi
        ;;
    --status|'')
        if is_active; then
            jq -cn \
                --arg text '☕' \
                --arg tooltip 'Coffee mode: enabled\nAutomatic suspend is blocked. Click to disable.' \
                --arg class active \
                '{text: $text, tooltip: $tooltip, class: $class}'
        else
            clear_state
            jq -cn \
                --arg text '󰛨' \
                --arg tooltip 'Coffee mode: disabled\nAutomatic suspend is enabled. Click to keep the computer awake.' \
                --arg class inactive \
                '{text: $text, tooltip: $tooltip, class: $class}'
        fi
        ;;
    *)
        printf 'Usage: %s [--toggle|--status]\n' "$0" >&2
        exit 2
        ;;
esac
