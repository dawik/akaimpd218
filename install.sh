#!/usr/bin/env bash
# Copy the script and the ring overlay to where Hyprland expects them.
# Copies, not links: login must not depend on this folder being mounted.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
install -Dm755 "$here/bin/akai-focus" ~/.local/bin/akai-focus
install -Dm644 "$here/akai-ring/shell.qml" ~/.config/akai-ring/shell.qml
echo "Installed. Restart with: pkill -f akai-focus; pkill aseqdump; setsid ~/.local/bin/akai-focus &"
