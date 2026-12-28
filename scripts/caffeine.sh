#!/usr/bin/bash
# Toggle: keep the screen on and the laptop awake (no idle dim, lock or suspend).
# Closing the lid still locks and suspends.
if systemctl --user is-active -q caffeine; then
    systemctl --user stop caffeine
    notify-send "Caffeine off" "Normal idle lock and suspend"
else
    systemd-run --user -q --collect --unit=caffeine \
        systemd-inhibit --what=idle --who=caffeine --why="Keep awake" sleep infinity
    notify-send "Caffeine on" "Screen stays awake"
fi
