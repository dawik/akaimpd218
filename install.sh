#!/usr/bin/env bash
# Copy everything to where it runs. Copies, not links: login must not depend on this folder being mounted.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

install -Dm755 "$here/bin/akai-focus" ~/.local/bin/akai-focus
install -Dm755 "$here/docs/make-layout.py" ~/.local/bin/akai-layout
for f in "$here"/scripts/*; do install -Dm755 "$f" ~/.local/bin/"$(basename "$f")"; done
for f in "$here"/akai-ring/*.qml; do install -Dm644 "$f" ~/.config/akai-ring/"$(basename "$f")"; done
"$here/docs/make-images.sh"
for f in "$here"/plugins/*/*; do install -Dm644 "$f" ~/.config/omarchy/plugins/"${f#"$here"/plugins/}"; done
for f in "$here"/systemd/*; do install -Dm644 "$f" ~/.config/systemd/user/"$(basename "$f")"; done
systemctl --user daemon-reload
systemctl --user enable akai-focus.service klim-dictate.service superwhisper-kb-sync.path

# Remove only the startup commands that previous installers added.
autostart=~/.config/hypr/autostart.lua
for name in akai-focus superwhisper-follow-layout; do
  old="o.launch_on_start(\"$HOME/.local/bin/$name\")"
  if grep -Fxq "$old" "$autostart"; then
    grep -Fxv "$old" "$autostart" > "$autostart.tmp" || [[ $? == 1 ]]
    mv "$autostart.tmp" "$autostart"
  fi
done
rm -f ~/.local/bin/superwhisper-follow-layout
line="o.launch_on_start(\"$HOME/.local/bin/keyboard-layout-sync\")"
grep -qF "$line" "$autostart" || echo "$line" >> "$autostart"

# A router from the old Hyprland startup command also reads the pads, so each pad acts two times.
systemctl --user stop akai-focus.service
pkill -f "^bash $HOME/.local/bin/akai-focus" || true
pkill -x aseqdump || true
systemctl --user start akai-focus.service
echo "At the next login, systemd will start the Akai service."
echo "To see the bar widgets, add davve.klim-dictate, davve.keyboard-layout and davve.voice-language to ~/.config/omarchy/shell.json."
