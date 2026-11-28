#!/bin/sh

mode=$1
readings=$(sensors -j | jq -r '."asus-isa-000a" | [.cpu_fan.fan1_input, .gpu_fan.fan2_input, .mid_fan.fan3_input] | map(floor) | @tsv') || exit 1
set -- $readings
cpu=${1:-0}
gpu=${2:-0}
mid=${3:-0}

max=$cpu
[ "$gpu" -gt "$max" ] && max=$gpu
[ "$mid" -gt "$max" ] && max=$mid

if [ "$mode" = "--active" ]; then
    [ "$max" -gt 0 ]
    exit
fi

jq -cn --arg text "󰈐 $max" --arg tooltip "Fans: CPU ${cpu} RPM | GPU ${gpu} RPM | Mid ${mid} RPM" \
    '{text: $text, tooltip: $tooltip}'
