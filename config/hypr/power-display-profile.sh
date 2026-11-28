#!/bin/sh

# Internal display settings selected from the current AC/battery power source.
# Adjust these values to suit your preferences.
INTERNAL_OUTPUT=eDP-2
INTERNAL_MODE=2560x1600
BATTERY_HZ=60
BATTERY_BRIGHTNESS=50%
AC_HZ=240
AC_BRIGHTNESS=90%
BRIGHTNESS_DEVICE=amdgpu_bl2
POLL_SECONDS=5

on_ac_power() {
    for device in $(upower -e 2>/dev/null | grep 'line_power_'); do
        if upower -i "$device" 2>/dev/null | grep -q 'online: *yes'; then
            return 0
        fi
    done

    return 1
}

apply_profile() {
    profile=$1

    case "$profile" in
        ac)
            hz=$AC_HZ
            brightness=$AC_BRIGHTNESS
            ;;
        battery)
            hz=$BATTERY_HZ
            brightness=$BATTERY_BRIGHTNESS
            ;;
    esac

    hyprctl eval "hl.monitor({ output = \"$INTERNAL_OUTPUT\", mode = \"$INTERNAL_MODE@$hz\", position = \"640x1080\", scale = 1 })" >/dev/null 2>&1 || true
    brightnessctl -d "$BRIGHTNESS_DEVICE" set "$brightness" >/dev/null 2>&1 || true
}

last_profile=
while :; do
    if on_ac_power; then
        profile=ac
    else
        profile=battery
    fi

    if [ "$profile" != "$last_profile" ]; then
        apply_profile "$profile"
        last_profile=$profile
    fi

    sleep "$POLL_SECONDS"
done
