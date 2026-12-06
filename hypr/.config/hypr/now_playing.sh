#!/usr/bin/env bash
status=$(playerctl status 2>/dev/null)
if [ "$status" = "Playing" ]; then
    icon=""
elif [ "$status" = "Paused" ]; then
    icon=""
else
    echo "󰎊  재생 중인 노래 없음"
    exit 0
fi

info=$(playerctl metadata --format "{{ title }} - {{ artist }}" 2>/dev/null)
echo "$icon  $info" | cut -c 1-38
