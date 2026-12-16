#!/usr/bin/env bash
# Copy everything to where it runs. Copies, not links: login must not depend on this folder being mounted.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

install -Dm755 "$here/bin/akai-focus" ~/.local/bin/akai-focus
install -Dm755 "$here/docs/make-layout.py" ~/.local/bin/akai-layout
for f in "$here"/scripts/*; do install -Dm755 "$f" ~/.local/bin/"$(basename "$f")"; done
for f in "$here"/akai-ring/*.qml; do install -Dm644 "$f" ~/.config/akai-ring/"$(basename "$f")"; done
"$here/docs/make-images.sh"
for f in "$here"/plugins/klim-dictate/*; do install -Dm644 "$f" ~/.config/omarchy/plugins/klim-dictate/"$(basename "$f")"; done
for f in "$here"/systemd/*; do install -Dm644 "$f" ~/.config/systemd/user/"$(basename "$f")"; done
systemctl --user daemon-reload
systemctl --user enable akai-focus.service klim-dictate.service superwhisper-kb-sync.path

# Remove only the startup command that the previous installer added.
autostart=~/.config/hypr/autostart.lua
old="o.launch_on_start(\"$HOME/.local/bin/akai-focus\")"
if grep -Fxq "$old" "$autostart"; then
  grep -Fxv "$old" "$autostart" > "$autostart.tmp" || [[ $? == 1 ]]
  mv "$autostart.tmp" "$autostart"
fi
line="o.launch_on_start(\"$HOME/.local/bin/superwhisper-follow-layout\")"
grep -qF "$line" "$autostart" || echo "$line" >> "$autostart"

# A router from the old Hyprland startup command also reads the pads, so each pad acts two times.
systemctl --user stop akai-focus.service
pkill -f "^bash $HOME/.local/bin/akai-focus" || true
pkill -x aseqdump || true
systemctl --user start akai-focus.service
echo "At the next login, systemd will start the Akai service."
echo "To see the KLIM toggle in the bar, add the plugin davve.klim-dictate to ~/.config/omarchy/shell.json."
