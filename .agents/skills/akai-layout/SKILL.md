---
name: akai-layout
description: Change a pad, knob, bank or label of the Akai MPD218 setup in this repo, and keep the script, the README, the layout picture and the help overlay in agreement. Use when asked to add, remove or rename a pad or knob, or when the overlay or the picture looks old. Triggers: akai, MPD218, pad, knob, bank, overlay, layout.svg.
---

# Akai MPD218 layout

There is one pad bank (notes 36-51). Note = 35 + pad number. Pad 1 is at the bottom left. Pad 13 is at the top left.

## Change a pad or a knob

1. Edit `bin/akai-focus`: the arm in the pad-press case, the `stateless` list, and `lights_sync` if the pad has a live light.
2. Edit the `PADS` or `KNOBS` table in `docs/make-layout.py`.
3. Edit `README.md`: the pad tables, the knob table, the light table, and the text.
4. Edit `akai-ring/help.qml` only if the overlay logic changes.
5. Run `docs/make-images.sh`. It writes `docs/layout.svg` and the overlay pictures in `~/.config/akai-ring`.
   It fails if the pads in `make-layout.py` differ from the pads in `bin/akai-focus`. Fix the difference, then run it again.
6. Run `./install.sh` to copy the script and the overlay files to where they run.
7. Run `bash -n bin/akai-focus`.
8. Commit all changed files together, then run `git push`. Always push.

## Rules

- Do not use `sed` with line numbers on `bin/akai-focus`. Lines move after each edit.
- After you remove a label, search for it: `grep -rn LABEL docs README.md bin ~/.config/akai-ring`.
- Tell the user to restart the script: `pkill -f akai-focus; pkill aseqdump; setsid ~/.local/bin/akai-focus &`.
- The script needs the Hyprland session environment (`WAYLAND_DISPLAY`, `HYPRLAND_INSTANCE_SIGNATURE`). If you start it from a tool shell without them, the help pad and the Hyprland pads fail. Copy them from a process of the session, for example from `/proc/<pid>/environ` of `quickshell`, before you start it.
