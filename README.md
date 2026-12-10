# Akai MPD218 control for Hyprland

This project lets the knobs and pads of an Akai MPD218 control the Hyprland desktop.
A small bash script reads the MIDI events and sends commands to Hyprland.

## Layout

Pad numbers and knob numbers follow the labels on the MPD218.
The pads send MIDI notes on channel 10 (note numbers 36 to 51).
The knobs send controller values (CC) between 0 and 127.

```
 KNOBS (CC)                      PADS (note)
                                 (bank A, pad 1 is bottom left)
 +-----+  +-----+
 | K1  |  | K2  |              +--------+--------+--------+--------+
 | CC3 |  | CC9 |              | 13     | 14     | 15     | 16     |
 +-----+  +-----+              | note48 | note49 | note50 | note51 |
 focus    focus                | TERM   | BROWSER| DISCORD| SPOTIFY|
 up/down  left/right           +--------+--------+--------+--------+
                                | 9      | 10     | 11     | 12     |
 +-----+  +-----+              | note44 | note45 | note46 | note47 |
 | K3  |  | K4  |              |        |        | RING   | CLOSE  |
 | CC12|  | CC13|              +--------+--------+--------+--------+
 +-----+  +-----+              | 5      | 6      | 7      | 8      |
 workspace workspace           | note40 | note41 | note42 | note43 |
 left     right                |        |        |        |        |
 screen   screen               +--------+--------+--------+--------+
                                | 1      | 2      | 3      | 4      |
 +-----+  +-----+              | note36 | note37 | note38 | note39 |
 | K5  |  | K6  |              | TALK   | LANG   | ENTER  |        |
 | CC14|  | CC15|              +--------+--------+--------+--------+
 +-----+  +-----+
 volume   window
          ring
```

| Control | Action |
| --- | --- |
| Knob 1 (CC3) | Clockwise: focus the window below. Counter-clockwise: focus the window above. |
| Knob 2 (CC9) | Clockwise: focus the window on the right. Counter-clockwise: focus the window on the left. |
| Knob 3 (CC12) | Next or previous workspace on the left screen. |
| Knob 4 (CC13) | Next or previous workspace on the right screen. |
| Knob 5 (CC14) | Change the output volume by 1% per click (maximum 100%). It shows the Omarchy volume OSD, like the volume keys. |
| Knob 6 (CC15) | Select a window in the ring (see below). |
| Pad 1 (note 36) | Push to talk. Hold it to dictate with Superwhisper, release it to stop and paste the text. It presses Enter after the paste when the "enter" setting is on. |
| Pad 2 (note 37) | Switch between Swedish and English. It runs `keyboard-layout-next`, the same as Alt+Right Shift. |
| Bank B, pad 1 (note 52) | Previous track (`omarchy-shell media previous`). |
| Bank B, pad 2 (note 53) | Play or pause (`omarchy-shell media playPause`). |
| Bank B, pad 3 (note 54) | Next track (`omarchy-shell media next`). |
| Bank B, pad 4 (note 55) | Mute or unmute the output, with the volume OSD. |
| Pad 3 (note 38) | Turn "enter after dictation" on or off. This is the same setting as the toggle in the Omarchy bar. The pad is lit while it is on. |
| Bank B, pad 16 (note 67) | Start the Omarchy screensaver (`omarchy-launch-screensaver force`), also when the screensaver idle setting is off. |
| Pad 11 (note 46) | Hold it to open the window ring, turn knob 6, and release to focus the selected window. A short tap keeps the ring open; tap again to focus. |
| Pad 12 (note 47) | Double tap (within 0.5 s) to close the focused window. When the ring is open, it closes the selected window. |
| Pad 13 (note 48) | Open a terminal in the directory of the focused window. This is the same as Super+Return. |
| Pad 14 (note 49) | Focus the browser, or start it if it is not open. |
| Pad 15 (note 50) | Focus Discord, or start it if it is not open. |
| Pad 16 (note 51) | Focus Spotify, or start it if it is not open. |

## Dictation and language

Pad 1 starts Superwhisper (`superwhisper start`) on press and stops it (`superwhisper stop`) on release.
The pad is dark while you hold it.
After the text is pasted, the script presses Enter if the "enter" setting is on. This is the same setting as the toggle in the Omarchy bar (`klim-dictate status`).
Pad 2 changes the keyboard layout. The scripts `superwhisper-follow-layout` and `superwhisper-kb-sync` then set the Superwhisper language and mode to match.
If Superwhisper is still loading, a press can fail with "Not ready: warming". Press again after a moment.

## Knob behavior

The knobs send absolute values, not relative steps.
The script treats a rising value as clockwise and a falling value as counter-clockwise.
One move needs `STEP` clicks (10 by default). Change `STEP` at the top of `bin/akai-focus`.
When a knob reaches an end stop, it sends no more events. Turn it back to go the other way.

Knob 5 changes the volume relative to its last position, so it does not make the volume jump.
The script sums the clicks and sends them about every 100 ms, so a fast turn does not queue many slow volume commands.

Knob 1 and knob 2 use Hyprland focus by direction.
At the last window, Hyprland can jump to the other screen or wrap to the far side.
Each screen owns a block of 10 workspaces. Knob 3 and knob 4 stay inside that block.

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

## Pad bank B

The MPD218 has three pad banks. Bank A sends notes 36 to 51, bank B sends notes 52 to 67 and bank C sends notes 68 to 83.
Press PAD BANK on the device to change bank.
Bank B uses its bottom row for media control:

```
 BANK B, bottom row
 +----------+----------+----------+----------+
 | 1        | 2        | 3        | 4        |
 | note52   | note53   | note54   | note55   |
 | PREVIOUS | PLAY/    | NEXT     | MUTE     |
 |          | PAUSE    |          |          |
 +----------+----------+----------+----------+
```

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
| Bank B pad 4 | The output is muted |
| Bank A pads 11, 12, 13 and bank B pads 1, 3, 16 | Always |

A background loop checks the state every 2 seconds. Pad presses update the lights at once.
The script sets the lights again each time it starts or the MPD218 reconnects.

## Find the numbers for other controls

Run `aseqdump -p MPD218` and press a pad or turn a knob.
The output shows the note number or the controller number.
Add the number to the `case` statements in `bin/akai-focus`.

## Known limits

- The script waits for the MPD218. If it is not connected, the script tries again every 2 seconds.
- The ring does not follow the Omarchy theme.
- Pads 4 to 10 of bank A, the rest of bank B and bank C are not used and are not lit.
- The pad lights are red only, with no brightness control.
