#!/bin/sh

case "$1" in
    cpu)
        label="CPU"
        icon="󰍛"
        path="/sys/devices/pci0000:00/0000:00:18.3/hwmon/hwmon7/temp1_input"
        ;;
    gpu)
        label="GPU"
        icon="󰢮"
        path="/sys/devices/pci0000:00/0000:00:08.1/0000:66:00.0/hwmon/hwmon6/temp1_input"
        ;;
    *)
        exit 1
        ;;
esac

read -r value < "$path" || exit 1
temperature=$((value / 1000))

if [ "$temperature" -lt 50 ]; then
    bar="▰"
    level="temp-1"
elif [ "$temperature" -lt 65 ]; then
    bar="▰"
    level="temp-2"
elif [ "$temperature" -lt 75 ]; then
    bar="▰"
    level="temp-3"
elif [ "$temperature" -lt 85 ]; then
    bar="▰"
    level="temp-4"
else
    bar="▰"
    level="temp-5"
fi

printf '{"text":"%s %s°C","tooltip":"%s temperature: %s°C","class":"%s"}\n' \
    "$icon" "$temperature" "$label" "$temperature" "$level"
