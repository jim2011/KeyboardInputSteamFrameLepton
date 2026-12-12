#!/usr/bin/env bash
set -euo pipefail

# 1. Locate Lepton's mounting.sh
LEPTON_MOUNTING=""
for candidate in \
    "$HOME/.local/share/Steam/steamapps/common/Lepton/liblepton/mounting.sh" \
    "$HOME/.steam/root/steamapps/common/Lepton/liblepton/mounting.sh" \
    "/usr/share/steam/compatibilitytools.d/lepton/liblepton/mounting.sh"; do
    if [[ -f "$candidate" ]]; then
        LEPTON_MOUNTING="$candidate"
        break
    fi
done

if [[ -z "$LEPTON_MOUNTING" ]]; then
    echo "Error: Could not find liblepton/mounting.sh"
    exit 1
fi

echo "Found Lepton mounting script at: $LEPTON_MOUNTING"

# 2. Install udev rule for USB HID boot keyboards (InterfaceClass 03, Protocol 01)
sudo tee /etc/udev/rules.d/99-lepton-usb-keyboard.rules > /dev/null << 'EOF'
SUBSYSTEM=="input", KERNEL=="event*", ATTRS{bInterfaceClass}=="03", ATTRS{bInterfaceProtocol}=="01", MODE="0666"
EOF
sudo udevadm control --reload-rules
sudo udevadm trigger
echo "Installed udev rule and updated device permissions."

# 3. Patch setup_podman_mounts() if not already patched
if grep -q "event-kbd" "$LEPTON_MOUNTING"; then
    echo "mounting.sh is already patched."
    exit 0
fi

cp "$LEPTON_MOUNTING" "${LEPTON_MOUNTING}.bak"

python3 - "$LEPTON_MOUNTING" << 'PY'
import sys, re

path = sys.argv[1]
with open(path, "r") as f:
    content = f.read()

patch = """
    # Pass physical USB keyboards into Android's EventHub
    for kbd_link in /dev/input/by-id/*-event-kbd; do
        if [[ -e "${kbd_link}" ]]; then
            local KBD_DEV
            KBD_DEV="$(readlink -f -- "${kbd_link}")"
            if [[ -c "${KBD_DEV}" ]]; then
                podman_mount_entry "${KBD_DEV}" "${KBD_DEV}" rw
            fi
        fi
    done
"""

pattern = r"(setup_podman_mounts\s*\(\)\s*\{.*?)(\n\})"
new_content, count = re.subn(pattern, r"\1" + patch + r"\2", content, count=1, flags=re.DOTALL)

if count != 1:
    sys.exit("Error: Could not locate setup_podman_mounts() block cleanly.")

with open(path, "w") as f:
    f.write(new_content)

print("Successfully patched setup_podman_mounts() in", path)
PY
