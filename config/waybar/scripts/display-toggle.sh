#!/usr/bin/env bash
# Waybar per-display toggle for Hyprland.
#
#   display-toggle.sh status "<monitor description>" [label]  -> JSON for waybar
#   display-toggle.sh click  "<monitor description>" [label]  -> toggle that display
#
# Each display gets its own waybar module, so every bar shows a button for
# every display; a display that is off shows a greyed-out button.
# Displays are matched by description (EDID), which survives port renames.
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/display-toggle"
SIGNAL=9   # must match "signal" in the waybar module config
ICON="🖵"

mkdir -p "$STATE_DIR"

DESC=${2:?usage: $0 status|click \"<monitor description>\" [label]}
LABEL=${3:-$DESC}
KEY=$(printf '%s' "$DESC" | tr -c 'A-Za-z0-9' '_')   # state file name

monitor()      { hyprctl monitors all -j | jq -c --arg d "$DESC" '.[] | select(.description == $d)'; }
active_count() { hyprctl monitors -j | jq length; }
lua_str()      { local s=${1//\\/\\\\}; printf '"%s"' "${s//\"/\\\"}"; }
refresh_bars() { pkill -RTMIN+$SIGNAL -x waybar || true; }

# Monitor changes apply asynchronously; wait until the display reports the
# expected disabled state (true/false), up to ~3 seconds.
wait_for() {
    local i
    for i in {1..30}; do
        [[ $(monitor | jq -r .disabled) == "$1" ]] && return 0
        sleep 0.1
    done
    return 1
}

disable_display() {
    # Remember the current layout so it comes back exactly the same.
    printf '%s\n' "$1" > "$STATE_DIR/$KEY.json"
    hyprctl eval "hl.monitor({ output = $(lua_str "desc:$DESC"), disabled = true })" >/dev/null
}

enable_display() {
    local saved="$STATE_DIR/$KEY.json" mode=preferred pos=auto scale=1 transform=0
    if [[ -f $saved ]]; then
        mode=$(jq -r '"\(.width)x\(.height)@\(.refreshRate * 100 | round / 100)"' "$saved")
        pos=$(jq -r '"\(.x)x\(.y)"' "$saved")
        scale=$(jq -r .scale "$saved")
        transform=$(jq -r .transform "$saved")
    fi
    hyprctl eval "hl.monitor({ output = $(lua_str "desc:$DESC"), disabled = false, mode = $(lua_str "$mode"), position = $(lua_str "$pos"), scale = $scale, transform = $transform })" >/dev/null
    rm -f "$saved"
}

cmd_status() {
    local mon
    mon=$(monitor)
    if [[ -z $mon ]]; then
        jq -cn --arg t "$ICON $LABEL" --arg l "$LABEL" '{text: $t, class: "missing", tooltip: "\($l): not connected"}'
    elif [[ $(jq -r .disabled <<<"$mon") == true ]]; then
        jq -cn --arg t "$ICON $LABEL" --arg l "$LABEL" '{text: $t, class: "off", tooltip: "\($l): off\nClick to turn on"}'
    else
        jq -cn --arg t "$ICON $LABEL" --arg l "$LABEL" --arg n "$(jq -r .name <<<"$mon")" \
            '{text: $t, class: "on", tooltip: "\($l) (\($n)): on\nClick to turn off"}'
    fi
}

cmd_click() {
    local mon
    mon=$(monitor)
    if [[ -z $mon ]]; then
        notify-send "Display toggle" "$LABEL is not connected."
        exit 0
    fi
    if [[ $(jq -r .disabled <<<"$mon") == true ]]; then
        enable_display
        wait_for false || notify-send "Display toggle" "Asked Hyprland to turn on $LABEL, but it is still off."
    else
        if (( $(active_count) <= 1 )); then
            notify-send "Display toggle" "$LABEL is the only active display; not turning it off."
            exit 0
        fi
        zenity --question --title="Display toggle" --text="Turn off $LABEL?" \
            --ok-label="Turn off" --cancel-label="Cancel" --width=320 2>/dev/null || exit 0
        disable_display "$mon"
        wait_for true || notify-send "Display toggle" "Asked Hyprland to turn off $LABEL, but it is still on."
    fi
    refresh_bars
}

case "$1" in
    status) cmd_status ;;
    click)  cmd_click ;;
    *) echo "usage: $0 status|click \"<monitor description>\" [label]" >&2; exit 2 ;;
esac
