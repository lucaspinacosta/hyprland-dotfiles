#!/bin/sh

status=$(tlp-stat -s 2>/dev/null)
profile=$(printf '%s\n' "$status" | awk -F '= ' '/^TLP profile/ { print $2; exit }')
source=$(printf '%s\n' "$status" | awk -F '= ' '/^Power source/ { print $2; exit }')
service=$(systemctl is-enabled tlp.service 2>/dev/null || true)

if [ -z "$profile" ]; then
    jq -cn --arg text 'TLP?' --arg tooltip 'TLP status is unavailable' --arg class error \
        '{text: $text, tooltip: $tooltip, class: $class}'
    exit 0
fi

case "$source" in
    BAT) class=battery ;;
    *) class=ac ;;
esac

jq -cn --arg text 'TLP' \
    --arg tooltip "TLP profile: $profile\nPower source: $source\nService: $service" \
    --arg class "$class" \
    '{text: $text, tooltip: $tooltip, class: $class}'
