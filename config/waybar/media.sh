#!/bin/sh

player=""

# Prefer a local player that is currently playing. KDE Connect exposes remote
# players too, but it should not take control away from the local player.
for candidate in $(playerctl -l 2>/dev/null); do
    [ "$(playerctl --player="$candidate" status 2>/dev/null)" = "Playing" ] || continue
    case "$candidate" in
        kdeconnect.*) [ -z "$player" ] && player="$candidate" ;;
        *) player="$candidate"; break ;;
    esac
done

# When nothing is playing, prefer a local player so its paused track remains
# visible and its controls are used.
if [ -z "$player" ]; then
    for candidate in $(playerctl -l 2>/dev/null); do
        case "$candidate" in
            kdeconnect.*) [ -z "$player" ] && player="$candidate" ;;
            *) player="$candidate"; break ;;
        esac
    done
fi

[ -n "$player" ] || exit 1

case "$1" in
    --available) exit 0 ;;
    previous|next|play-pause)
        exec playerctl --player="$player" "$1"
        ;;
esac

status=$(playerctl --player="$player" status 2>/dev/null) || exit 1
metadata=$(playerctl --player="$player" metadata --format '{{artist}} - {{title}}' 2>/dev/null) || exit 1
[ -n "$metadata" ] || exit 1

case "$status" in
    Playing)
        icon="󰏤"
        class="playing"
        ;;
    *)
        icon="󰐊"
        class="paused"
        ;;
esac

text=" $icon | $metadata"
jq -cn --arg text "$text" --arg tooltip "$metadata ($status)" --arg class "$class" \
    '{text: $text, tooltip: $tooltip, class: $class}'
