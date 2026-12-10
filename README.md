# Akai MPD218 control for Hyprland

This project lets the knobs and pads of an Akai MPD218 control the Hyprland desktop.
A small bash script reads the MIDI events and sends commands to Hyprland.

## Layout

![MPD218 layout](docs/layout.svg)

The MPD218 has 3 pad banks (PAD BANK button) and 3 knob banks (KNOB BANK button).
Pad notes (channel 10): bank A 36-51, bank B 52-67, bank C 68-83. Pad 1 is at the bottom left.
Knob controllers (CC): bank A 3, 9, 12, 13, 14, 15. Bank B 16-21. Bank C 22-27. The CC numbers of bank B and C are [INFERENCE] from the MPD218 default preset: check them with `aseqdump -p MPD218`.

Ergonomics:
- The keys that you use most are in bank A and in the bottom row. Push to talk is pad 1, in the corner.
- Pairs sit next to each other (volume down and up, previous and next track, move window to the left and right screen).
- Hold the ring pad (pad 11) with your right hand and turn knob 6 with your left hand.
- Bank A pads that cannot be undone (close window, pad 12) need a double tap. Screensaver is in the far corner of bank B.
- Knob 6 is the volume in bank A. While the window ring is open, it picks a window instead. Knob 5 of bank B is also the volume.

### Pad bank A: work

```
| 13 TERM      | 14 BROWSER   | 15 DISCORD   | 16 SPOTIFY   |
| 9 SCREENSHOT | 10 MENU      | 11 RING      | 12 CLOSE     |
| 5 SPLIT      | 6 LAYOUT     | 7 WIN>LEFT   | 8 WIN>RIGHT  |
| 1 TALK       | 2 LANG       | 3 ENTER      | 4 HELP       |
```

| Pad (note) | Action |
| --- | --- |
| 1 (36) | Push to talk. Hold it to dictate with Superwhisper, release it to stop and paste. It presses Enter after the paste when the "enter" setting is on. |
| 2 (37) | Switch between Swedish and English (`keyboard-layout-next`). |
| 3 (38) | Turn "enter after dictation" on or off. Lit while on. |
| 4 (39) | Hold it to show the pad bank and the knob bank in use over the screen (`akai-ring/help.qml`), cut out of the layout picture. Release it to hide the picture. A short tap (under 0.3 s) keeps the picture shown; tap again to hide it. Pad 4 of bank B (note 55) and of bank C (note 71) do the same. |
| 5 (40) | Toggle the window split. |
| 6 (41) | Cycle the workspace layout (`hypr-layout-cycle`). |
| 7, 8 (42, 43) | Move the focused window to the left or right screen. |
| 9 (44) | Screenshot (`omarchy-capture-screenshot`). |
| 10 (45) | Open the Omarchy menu. |
| 11 (46) | Hold it to open the window ring, turn knob 6, and release to focus the selected window. A short tap keeps the ring open; tap again to focus. |
| 12 (47) | Double tap (within 0.5 s) to close the focused window. When the ring is open, it closes the selected window. |
| 13 (48) | Open a terminal in the directory of the focused window. |
| 14, 15, 16 (49-51) | Focus the browser, Discord or Spotify, or start it. |

### Pad bank B: media and system

```
| 13          | 14          | 15          | 16 SCREENSAVER |
| 9 BRIGHT -  | 10 BRIGHT + | 11 BACKGROUND | 12           |
| 5 VOL DOWN  | 6 VOL UP    | 7 OUTPUT    | 8 MUTE         |
| 1 PREVIOUS  | 2 PLAY/PAUSE| 3 NEXT      | 4 HELP         |
```

Pad 9 and pad 10 (notes 60, 61) change the display brightness by 5%. Pad 11 (note 62) shows the next background.
Pad 7 (note 58) switches the audio output. Pad 16 (note 67) starts the screensaver.
Pad 8 (note 59) mutes the output. Pad 4 (note 55) shows the banks in use (hold, or tap to keep them shown).
Pad 2 is lit while a media player plays. Pad 8 is lit while the output is muted.

### Pad bank C

Pad 4 (note 71) shows the banks in use (hold, or tap to keep them shown). The other pads (notes 68-83) are not used yet.

### Knobs

| Knob | Bank A: navigate | Bank B: audio and display | Bank C: windows |
| --- | --- | --- | --- |
| 1 | Focus the previous or next window (CC3) | Display brightness (CC16) | Move the window up or down (CC22) |
| 2 | Move the window to the previous or next place (CC9) | | Move the window left or right (CC23) |
| 3 | Previous or next workspace on the active screen (CC12) | | |
| 4 | | Previous or next track (CC19) | |
| 5 | | Volume (CC20) | |
| 6 | Volume, or the window ring while it is open (CC15) | Microphone volume, with the volume OSD (CC21) | Window ring (CC27) |

## Dictation and language

Pad 1 starts Superwhisper (`superwhisper start`) on press and stops it (`superwhisper stop`) on release.
The pad is dark while you hold it.
After the text is pasted, the script presses Enter if the "enter" setting is on. This is the same setting as the toggle in the Omarchy bar (`klim-dictate status`).
Pad 2 changes the keyboard layout. The scripts `superwhisper-follow-layout` and `superwhisper-kb-sync` then set the Superwhisper language and mode to match.
If Superwhisper is still loading, a press can fail with "Not ready: warming". Press again after a moment.

## Knob behavior

The knobs send absolute values, not relative steps.
The script treats a rising value as clockwise and a falling value as counter-clockwise.
One move needs `STEP` clicks (7 by default). Change `STEP` at the top of `bin/akai-focus`.
When a knob reaches an end stop, it sends no more events. Turn it back to go the other way.

Knob 6 of bank A (when the ring is closed) and knob 5 of bank B change the volume relative to its last position, so it does not make the volume jump.
The script sums the clicks and sends them about every 100 ms, so a fast turn does not queue many slow volume commands.

Knob 1 goes through the visible windows in a fixed order: screen by screen from left to right, then window by window from left to right and top to bottom. Clockwise goes to the next window and counter-clockwise to the previous one. It continues on the next screen and stops at the first and the last window.
Knob 2 uses the same order. It swaps the focused window with the previous or next window, also across screens. At the first or last window it moves the window to the screen on that side, also when that screen has no windows. Hyprland does not swap a fullscreen window.

Each screen owns a block of 10 workspaces. Knob 3 stays inside the block of the active screen (the screen with the focused window).

## The window ring

```
              +----------+
              | Window A |   A = the focused window
              +----------+
   +--------+              +--------+
   | Win. D |    title     | Win. B |   The title of the
   +--------+              +--------+   selected window shows
              +----------+              in the middle.
              | Window C |
              +----------+
```

1. Hold pad 11. A ring of all open windows appears on the focused screen.
2. Turn knob 6 to select a window. The selected tile is larger and has a blue border.
3. Release pad 11 to focus the selected window. If you release it within 0.3 s, the ring stays open. Press pad 11 again to focus.
4. Double tap pad 12 to close the selected window. The ring stays open.

The ring shows windows, not applications.
The overlay is a separate Quickshell window (`akai-ring/shell.qml`).
It does not take mouse input or keyboard focus. There is no cancel action.

## Files

| File | Purpose |
| --- | --- |
| `bin/akai-focus` | Main script. It reads MIDI events with `aseqdump`, runs the actions and sets the pad lights. |
| `akai-ring/shell.qml` | Quickshell overlay for the window ring. |
| `docs/make-layout.py` | Writes `docs/layout.svg` (the knobs and the pads of each bank, like the MPD218 front panel). Run `python3 docs/make-layout.py` after you change a label. |
| `akai-ring/help.qml` | Quickshell overlay that shows the pad bank and the knob bank in use while pad 4 is held or after a tap. `install.sh` cuts the pictures of the banks out of `docs/layout.svg`. |
| `scripts/rex-terminal` | Opens the Rex Rune terminal for a window's directory (pad 13). |
| `scripts/keyboard-layout-next` | Switches the keyboard layout, Swedish and English (pad 2). |
| `scripts/superwhisper-follow-layout` | Sets the Superwhisper language to match the keyboard layout. |
| `scripts/superwhisper-kb-sync` | Sets the Superwhisper mode from the language. |
| `scripts/klim-dictate` | Holds the "enter after dictation" setting (pad 3) and dictates with the KLIM microphone. |
| `plugins/klim-dictate/` | Omarchy bar widget for the klim-dictate settings. |
| `systemd/` | User units for `klim-dictate` and `superwhisper-kb-sync`. |
| `install.sh` | Copies the files to their run locations, enables the units and adds the autostart lines. |

## Setup

Requirements: Hyprland (Lua config), Quickshell, Omarchy, Superwhisper, Rex, `aseqdump` and `amidi` (alsa-utils), `jq`, `pactl`, `busctl`, `wtype` and `parec`.
The MPD218 must use its default controller and note numbers (preset 1).

1. Run `./install.sh`. It copies all files, enables the two user units, and adds the autostart lines for `akai-focus` and `superwhisper-follow-layout` to `~/.config/hypr/autostart.lua` if they are missing.
2. Add the plugin `davve.klim-dictate` to the bar in `~/.config/omarchy/shell.json` (optional, for the bar toggle).
3. Run `hyprctl reload`, or log out and in again.

To restart the script by hand, use these commands:

```bash
pkill -f akai-focus; pkill aseqdump
setsid ~/.local/bin/akai-focus >/dev/null 2>&1 &
```

After you change a file in this repository, run `./install.sh` again and restart the script.

## Pad banks

Press PAD BANK on the device to change bank. See Layout above.

## Pad lights

The pads have red backlights. You can switch them on and off from the computer.
You cannot change the color or the brightness. The knobs have no lights.

| Action | MIDI message (channel 10) |
| --- | --- |
| Pad on | Note on, note 36 to 51, any velocity above 0 |
| Pad off | Note off, same note |

Test results for pads 13 to 16 (pads 1 to 12 were not tested):
- All four pads lit red.
- Velocities 127, 96, 64 and 1 gave the same brightness.

Example for pad 13 (note 48, hex 30). The port name comes from `amidi -l`:

```bash
amidi -p hw:5,0,0 -S '99 30 7F'   # pad 13 on
amidi -p hw:5,0,0 -S '89 30 00'   # pad 13 off
```

The pad lights show state (`lights_sync` in `bin/akai-focus`). Pads that have no state are always lit and go dark while you press them. The other pads are lit while their state is active:

| Pad | Lit when |
| --- | --- |
| Bank A pad 1 | Dictation is recording (you hold the pad) |
| Bank A pad 2 | The language is Swedish |
| Bank A pad 3 | "Enter after dictation" is on |
| Bank A pad 14, 15, 16 | A browser, Discord or Spotify window is open |
| Bank B pad 2 | A media player is playing |
| Bank B pad 8 | The output is muted |
| All other used pads | Always |

A background loop checks the state every 2 seconds. Pad presses update the lights at once.
The script sets the lights again each time it starts or the MPD218 reconnects.

## Find the numbers for other controls

Run `aseqdump -p MPD218` and press a pad or turn a knob.
The output shows the note number or the controller number.
Add the number to the `case` statements in `bin/akai-focus`.

## Known limits

- The script waits for the MPD218. If it is not connected, the script tries again every 2 seconds.
- The ring does not follow the Omarchy theme.
- Bank B pads 12 to 15, and the knobs 2 and 3 of bank B, 3 to 6 of bank C (except 6), are not used.
- The pad lights are red only, with no brightness control.
