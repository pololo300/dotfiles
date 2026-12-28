#!/usr/bin/env sh

scrDir="$(dirname "$(realpath "$0")")"
source "${scrDir}/globalcontrol.sh"
pkgChk=("io.missioncenter.MissionCenter" "htop" "btop" "top")

# Terminal used to launch the monitor. Previously scraped from keybindings.conf,
# which no longer exists (config is now hyprland.lua) and whose grep never matched.
term="${TERMINAL:-kitty}"

for sysMon in "${!pkgChk[@]}"; do
    if pkg_installed "${pkgChk[sysMon]}" ; then
        pkill -x "${pkgChk[sysMon]}" || ${term} "${pkgChk[sysMon]}" &
        break
    fi
done

