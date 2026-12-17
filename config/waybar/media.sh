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

if [ -z "$player" ]; then
    [ "$1" = "--details" ] && printf '{}\n'
    exit 1
fi

case "$1" in
    --available) exit 0 ;;
    --details)
        status=$(playerctl --player="$player" status 2>/dev/null) || { printf '{}\n'; exit 0; }
        title=$(playerctl --player="$player" metadata --format '{{title}}' 2>/dev/null)
        artist=$(playerctl --player="$player" metadata --format '{{artist}}' 2>/dev/null)
        art=$(playerctl --player="$player" metadata --format '{{mpris:artUrl}}' 2>/dev/null)
        length=$(playerctl --player="$player" metadata --format '{{mpris:length}}' 2>/dev/null)
        position=$(playerctl --player="$player" position 2>/dev/null)
        jq -cn --arg title "$title" --arg artist "$artist" --arg art "$art" \
            --arg status "$status" --arg length "$length" --arg position "$position" \
            '{available:true, title:$title, artist:$artist, playing:($status == "Playing"),
              art:(if $art | test("^https://i\\.scdn\\.co/image/[a-zA-Z0-9]+$") then $art else "" end),
              duration:(($length | tonumber? // 0) / 1000000 | if . > 0 then . else 0 end),
              position:($position | tonumber? // 0 | if . > 0 then . else 0 end)}'
        exit
        ;;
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
