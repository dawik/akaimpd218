#!/usr/bin/env bash
# Copy everything to where it runs. Copies, not links: login must not depend on this folder being mounted.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

install -Dm755 "$here/bin/akai-focus" ~/.local/bin/akai-focus
for f in "$here"/scripts/*; do install -Dm755 "$f" ~/.local/bin/"$(basename "$f")"; done
for f in "$here"/akai-ring/*.qml; do install -Dm644 "$f" ~/.config/akai-ring/"$(basename "$f")"; done
# Cut the pictures of the single banks out of the layout picture: crop <name> <x y width height>
crop() {
  sed -e "s|viewBox=\"[^\"]*\" width=\"[^\"]*\" height=\"[^\"]*\"|viewBox=\"$2 $3 $4 $5\" width=\"$4\" height=\"$5\"|" \
      -e 's|<rect width="[0-9]*" height="[0-9]*" fill="#161616"|<rect x="-9999" y="-9999" width="99999" height="99999" fill="#161616"|' \
      "$here/docs/layout.svg" | install -Dm644 /dev/stdin ~/.config/akai-ring/"$1".svg
}
crop pads-A 24 88 470 330;  crop pads-B 504 88 470 330;  crop pads-C 24 418 470 60
crop knobs-A 504 466 146 328;  crop knobs-B 656 466 146 328;  crop knobs-C 808 466 156 328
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
