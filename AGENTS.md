# Rules for this repo

When you change a pad, a knob, a bank, or a label, update all of these in the same commit:

1. `bin/akai-focus` (the action, the `stateless` list, the lights).
2. `docs/make-layout.py`, then run `docs/make-images.sh` to write `docs/layout.svg` and the overlay pictures. It fails if the pads differ from `bin/akai-focus`.
3. `README.md` (the pad tables, the knob table, the light table, the text).
4. `akai-ring/help.qml` (the help overlay), if the change affects what it shows.

After the change, run `./install.sh`. The overlay and the script run from copies in `~/.config/akai-ring` and `~/.local/bin`. The copies stay old until `install.sh` runs. Delete files in `~/.config/akai-ring` that `install.sh` no longer writes.

Commit the change, then push it with `git push`. Always push.

The skill `akai-layout` (`.agents/skills/akai-layout/SKILL.md`) has the full steps.
