#!/usr/bin/env bash
# Select a screen region, OCR it and copy the text to the clipboard.
set -o pipefail

region=$(slurp) || exit 0 # cancelled

# Every installed language except osd (orientation data, not a language)
langs=$(tesseract --list-langs 2>/dev/null | tail -n +2 | grep -vx osd | paste -sd+)

# Upscaled capture: tesseract does much better on small screen text
if ! text=$(grim -s 3 -g "$region" - | tesseract stdin stdout -l "$langs" --psm 6 2>/dev/null); then
    notify-send -u critical "OCR" "Ha fallat la captura o el reconeixement"
    exit 1
fi

if [[ -z "${text//[[:space:]]/}" ]]; then
    notify-send "OCR" "No s'ha trobat text"
    exit 0
fi

printf '%s' "$text" | wl-copy
notify-send "OCR copiat" "${text:0:200}"
