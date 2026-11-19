#!/usr/bin/env bash
# Toggle the left monitor (BenQ GW2790QT) on/off in Hyprland.
set -euo pipefail

DESC="BNQ BenQ GW2790QT F1R00348019"
OUTPUT="desc:$DESC"

# `hyprctl monitors` lists only active outputs
if hyprctl monitors -j | jq -e --arg d "$DESC" 'any(.[]; .description == $d)' >/dev/null; then
    hyprctl eval "hl.monitor({ output = \"$OUTPUT\", disabled = true })"
else
    hyprctl eval "hl.monitor({ output = \"$OUTPUT\", mode = \"2560x1440@59.95\", position = \"0x0\", scale = 1 })"
fi
