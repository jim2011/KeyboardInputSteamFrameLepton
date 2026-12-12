#!/usr/bin/env bash
set -euo pipefail

# 1. Remove the custom udev rule and reset device permissions
if [[ -f /etc/udev/rules.d/99-lepton-usb-keyboard.rules ]]; then
    sudo rm /etc/udev/rules.d/99-lepton-usb-keyboard.rules
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    echo "Removed udev rule and reset device permissions."
else
    echo "udev rule already removed."
fi

# 2. Locate and restore Lepton's original mounting.sh from backup
for candidate in \
    "$HOME/.local/share/Steam/steamapps/common/Lepton/liblepton/mounting.sh" \
    "$HOME/.steam/root/steamapps/common/Lepton/liblepton/mounting.sh" \
    "/usr/share/steam/compatibilitytools.d/lepton/liblepton/mounting.sh"; do
    if [[ -f "${candidate}.bak" ]]; then
        mv -f "${candidate}.bak" "$candidate"
        echo "Restored original $candidate from backup."
        break
    fi
done
