#!/usr/bin/env sh
while true; do
    bat=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1)
    printf 'BAT %s%% | %s\n' "${bat:-?}" "$(date +'%a %b %d %H:%M')"
    sleep 5
done
