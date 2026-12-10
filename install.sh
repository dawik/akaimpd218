#!/usr/bin/env bash
# Copy everything to where it runs. Copies, not links: login must not depend on this folder being mounted.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

install -Dm755 "$here/bin/akai-focus" ~/.local/bin/akai-focus
for f in "$here"/scripts/*; do install -Dm755 "$f" ~/.local/bin/"$(basename "$f")"; done
for f in "$here"/akai-ring/*.qml; do install -Dm644 "$f" ~/.config/akai-ring/"$(basename "$f")"; done
install -Dm644 "$here/docs/layout.svg" ~/.config/akai-ring/layout.svg
for f in "$here"/plugins/klim-dictate/*; do install -Dm644 "$f" ~/.config/omarchy/plugins/klim-dictate/"$(basename "$f")"; done
for f in "$here"/systemd/*; do install -Dm644 "$f" ~/.config/systemd/user/"$(basename "$f")"; done
systemctl --user daemon-reload
systemctl --user enable klim-dictate.service superwhisper-kb-sync.path

# Hyprland autostart: add the two lines when they are missing.
autostart=~/.config/hypr/autostart.lua
for cmd in superwhisper-follow-layout akai-focus; do
  line="o.launch_on_start(\"$HOME/.local/bin/$cmd\")"
  grep -qF "$line" "$autostart" || echo "$line" >> "$autostart"
done

echo "Installed. Restart the script with: pkill -f akai-focus; pkill aseqdump; setsid ~/.local/bin/akai-focus &"
echo "To see the KLIM toggle in the bar, add the plugin davve.klim-dictate to ~/.config/omarchy/shell.json."
