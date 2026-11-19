#!/usr/bin/env bash
# One-time setup for time-of-day qylock themes. Safe to re-run; re-run it
# after changing the schedule in time-theme.sh so the login screen picks it up.
#
#   1. Moves the qylock repo from ~/Downloads to ~/.local/share/qylock
#   2. Installs the scheduled themes for SDDM (login screen)
#   3. Adds a systemd timer that switches the SDDM theme at each time boundary
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
OLD_REPO="$HOME/Downloads/qylock"
REPO="$HOME/.local/share/qylock"
SDDM_THEMES="/usr/share/sddm/themes"
SDDM_CONF="/etc/sddm.conf.d/theme.conf"
BIN="/usr/local/bin/qylock-time-theme"

# 1. Move the repo out of Downloads
if [ -d "$OLD_REPO" ] && [ ! -e "$REPO" ]; then
    mv "$OLD_REPO" "$REPO"
    echo "Moved $OLD_REPO -> $REPO"
fi
[ -d "$REPO/themes" ] || { echo "qylock themes not found in $REPO" >&2; exit 1; }

# 2. Install the scheduled themes for SDDM
mapfile -t THEMES < <(bash "$HERE/time-theme.sh" --list | sort -u)
for t in "${THEMES[@]}"; do
    [ -f "$REPO/themes/$t/Main.qml" ] || { echo "Theme '$t' not found in $REPO/themes" >&2; exit 1; }
done
sudo mkdir -p "$SDDM_THEMES" "$(dirname "$SDDM_CONF")"
for t in "${THEMES[@]}"; do
    sudo rm -rf "${SDDM_THEMES:?}/$t"
    sudo cp -r "$REPO/themes/$t" "$SDDM_THEMES/$t"
    echo "Installed SDDM theme: $t"
done

# Root-owned copy of the schedule, so the root timer never runs a user-writable file
sudo install -Dm755 "$HERE/time-theme.sh" "$BIN"

# 3. Switch the login theme at boot and at each boundary
sudo tee /etc/systemd/system/qylock-sddm-theme.service > /dev/null <<UNIT
[Unit]
Description=Set the SDDM theme for the current time of day
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=$BIN --sddm

[Install]
WantedBy=multi-user.target
UNIT

sudo tee /etc/systemd/system/qylock-sddm-theme.timer > /dev/null <<UNIT
[Unit]
Description=Switch the SDDM theme at 5:00, 10:00, 17:00 and 21:00

[Timer]
OnCalendar=*-*-* 05,10,17,21:00:00
Persistent=true

[Install]
WantedBy=timers.target
UNIT

# SDDM always uses "qylock-time", a symlink the service repoints
if [ -f "$SDDM_CONF" ] && grep -q '^Current=' "$SDDM_CONF"; then
    sudo sed -i 's|^Current=.*|Current=qylock-time|' "$SDDM_CONF"
elif [ -f "$SDDM_CONF" ] && grep -q '^\[Theme\]' "$SDDM_CONF"; then
    sudo sed -i '/^\[Theme\]/a Current=qylock-time' "$SDDM_CONF"
else
    printf '\n[Theme]\nCurrent=qylock-time\n' | sudo tee -a "$SDDM_CONF" > /dev/null
fi

sudo systemctl daemon-reload
sudo systemctl enable qylock-sddm-theme.service
sudo systemctl enable --now qylock-sddm-theme.timer
sudo systemctl start qylock-sddm-theme.service

echo "Login theme now: $(readlink "$SDDM_THEMES/qylock-time")"
