---
name: akai-layout
description: Change a pad, knob, bank or label of the Akai MPD218 setup in this repo, and keep the script, the README, the layout picture and the help overlay in agreement. Use when asked to add, remove or rename a pad or knob, or when the overlay or the picture looks old. Triggers: akai, MPD218, pad, knob, bank, overlay, layout.svg.
---

# Akai MPD218 layout

There are two pad banks: A (notes 36-51, note = 35 + pad number) and B, the agent bank (notes 52-67, note = 51 + pad number). Pad 1 is at the bottom left. Pad 13 is at the top left.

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
- After a change, restart the script: `pkill -f akai-focus; pkill aseqdump`, then start it as in the next rule.
- Start the script through Hyprland, not from a tool shell: `hyprctl dispatch 'hl.dsp.exec_cmd("$HOME/.local/bin/akai-focus")'`, with `WAYLAND_DISPLAY` and `HYPRLAND_INSTANCE_SIGNATURE` taken from `/proc/<pid>/environ` of `quickshell`. A tool shell has no session environment, so the help pad fails. It also sets `NoNewPrivs`, so `pkexec` fails and the theme knob cannot retint the browser. Check with `grep NoNewPrivs /proc/<pid>/status`; it must be 0.
