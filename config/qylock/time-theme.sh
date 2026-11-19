#!/usr/bin/env bash
# Picks the qylock theme for the current time of day.
#
#   time-theme.sh          print the theme for right now
#   time-theme.sh --list   print every theme in the schedule
#   time-theme.sh --sddm   (root) point the SDDM login theme at it
#
# Set QYLOCK_HOUR=0..23 to preview another time of day.

MORNING="pixel-skyscrapers"   # 05:00 - 09:59
DAY="enfield"                 # 10:00 - 16:59
EVENING="pixel-dusk-city"     # 17:00 - 20:59
NIGHT="pixel-night-city"      # 21:00 - 04:59

SDDM_LINK="/usr/share/sddm/themes/qylock-time"

hour="${QYLOCK_HOUR:-$(date +%H)}"
hour=$((10#$hour))

if   ((hour >= 5  && hour < 10)); then theme="$MORNING"
elif ((hour >= 10 && hour < 17)); then theme="$DAY"
elif ((hour >= 17 && hour < 21)); then theme="$EVENING"
else                                   theme="$NIGHT"
fi

case "${1:-}" in
    --list) printf '%s\n' "$MORNING" "$DAY" "$EVENING" "$NIGHT" ;;
    --sddm) ln -sfn "$theme" "$SDDM_LINK" ;;
    *)      echo "$theme" ;;
esac
