# Akai MPD218 control for Hyprland

This project lets the knobs and pads of an Akai MPD218 control the Hyprland desktop.
A small bash script reads the MIDI events and sends commands to Hyprland.

## Layout

![MPD218 layout](docs/layout.svg)

The MPD218 has 3 pad banks (PAD BANK button) and 3 knob banks (KNOB BANK button).
Pad notes (channel 10): bank A 36-51, bank B 52-67, bank C 68-83. Pad 1 is at the bottom left.
Knob controllers (CC): bank A 3, 9, 12, 13, 14, 15. Bank B 16-21. The CC numbers of banks B and C are [INFERENCE] from the MPD218 default preset: check them with `aseqdump -p MPD218`. Bank C (22-27) controls the Philips Hue lights.

Ergonomics:
- Push to talk is pad 1, in the corner.
- Previous, play/pause and next sit next to each other (pads 9, 10, 11).
- Hold the ring pad (pad 8) with your right hand and turn knob 6 with your left hand. The close pad (pad 12) is above it.
- The close pad needs a double tap, because you cannot undo it.
- Knob 6 is the volume in bank A. While the window ring is open, it picks a window instead. Knob 6 of bank B is also the volume.

### Pads, bank A

```
| 13 TERM      | 14 BROWSER   | 15 DISCORD   | 16 SPOTIFY   |
| 9 PREVIOUS   | 10 PLAY/PAUSE| 11 NEXT      | 12 CLOSE     |
| 5 QUAKE      | 6 MOD        | 7 LOCK       | 8 RING       |
| 1 TALK       | 2 LANG       | 3 ENTER      | 4 HELP       |
```

| Pad (note) | Action |
| --- | --- |
| 1 (36) | Push to talk. Hold it to dictate with Superwhisper, release it to stop and paste. It presses Enter after the paste when the "enter" setting is on. |
| 2 (37) | Switch the dictation language between Swedish and English (`superwhisper-language-next`). The keyboard layout does not change. |
| 3 (38) | Tap to press Enter. Hold it for 0.5 s or more to turn "enter after dictation" on or off. Lit while on. |
| 4 (39) | Hold it to see only the current pad and knob banks. Release it to hide help. Tap it for less than 0.3 s to keep help open. Tap it again to close help. |
| 5 (40) | Show or hide the Quake console terminal. |
| 6 (41) | Hold MOD to change the action of knob 2 or pad 15 in bank A, or of the locked Rex controls. A tap alone does nothing. |
| 7 (42) | Lock bank A on the focused window, or unlock it. See [Lock on a window](#lock-on-a-window). Lit while locked. |
| 8 (43) | Hold it to open the window ring, turn knob 6, and release to focus the selected window. A short tap keeps the ring open; tap again to focus. |
| 9 (44) | Previous track. |
| 10 (45) | Play or pause. Lit while a media player plays. |
| 11 (46) | Next track. |
| 12 (47) | Double tap (within 0.5 s) to close the focused window. When the ring is open, it closes the selected window. |
| 13 (48) | Open a terminal in the directory of the focused window. |
| 14, 16 (49, 51) | Focus the browser or Spotify, or start it. |
| 15 (50) | Focus or start Discord. If Discord has focus, focus or start irssi. Hold MOD to go directly to irssi. |

### Pads, bank B (agent)

Press PAD BANK on the MPD218 to select bank B. The pads send keys or text to the focused window, for example an agent in a terminal.

```
| 13 TEST      | 14 DIFF      | 15 COMMIT x2 | 16 PUSH x2   |
| 9 SCROLL UP  | 10 SCROLL DN | 11 BACKGROUND | 12 SCREENSAVER |
| 5 NEW        | 6 COMPACT    | 7 CONTINUE   | 8 STOP       |
| 1 TALK+SEND  | 2 YES        | 3 NO         | 4 HELP       |
```

| Pad (note) | Action |
| --- | --- |
| 1 (52) | Push to talk like pad 1 of bank A, but it always presses Enter after the paste. |
| 2, 3 (53, 54) | Type `y` or `n`. |
| 4 (55) | Same as pad 4 of bank A (the help picture). |
| 5, 6, 7 (56, 57, 58) | Type `/new`, `/compact` or `continue`, then Enter. |
| 8 (59) | Press Escape. |
| 12 (63) | Start the screensaver (`omarchy-launch-screensaver force`). Press it again to stop the screensaver. |
| 9, 10 (60, 61) | Press Shift+Page Up or Shift+Page Down. Whether your terminal scrolls with these keys is [INFERENCE]: not tested. |
| 11 (62) | Show the next background. The OSD shows its file name. If the background has an intro video (`intros/<name>.mp4` in the theme), the intro plays (not when background intros are off). |
| 13, 14 (64, 65) | Type "run the tests and fix any failures" or "show the git diff and summarize it", then Enter. |
| 15, 16 (66, 67) | Double tap (within 0.5 s) to type "commit the changes" or "push the commits", then Enter. |

The keys go to the window that has focus. If the wrong window has focus, the text goes there.

### Lock on a window

Pad 7 locks bank A on the active Rex Rune, Slipstream or Godot template game window.
If the lock succeeds, a light sweeps across the bank A pads to the right and back once, and the window border turns red and black. If the window has no locked layout, all pads flash three times and the OSD shows the window class.
Pad 7 stays lit until you unlock the window. Press pad 7 again to unlock.
For Rex Rune, the lock changes the pads and knobs 1 and 2. For Slipstream, it changes pads 1, 3 and 9 and all six knobs.
If the locked window closes, the next locked action unlocks. Banks B and C do not change. Help (pad 4) shows the locked layout.
The unlock sets the border back to the `general:col.active_border` and `general:col.inactive_border` values of that time. After a theme change, that window keeps the old border until it closes.

```
| 13 NEW TAB   | 14 BROWSER   | 15 DISCORD   | 16 SPOTIFY   |
| 9 PROMPT UP  | 10 ZOOM      | 11 PROMPT DN | 12 CLOSE x2  |
| 5 PALETTE    | 6 MOD        | 7 UNLOCK     | 8 NEEDS YOU  |
| 1 TALK       | 2 LANG       | 3 SIDEBAR    | 4 HELP       |
```

| Control | Action in Rex Rune |
| --- | --- |
| Pad 3 | Show or hide the sidebar (Ctrl+Shift+B). |
| Pad 5 | Open the command palette (Ctrl+Shift+P). |
| Pad 8 | Go to the next pane whose program waits for you (state `blocked`). If there is none, go to a program that stopped (`done` or `error`). |
| Pad 9, 11 | Go to the previous or next prompt in the scrollback (Ctrl+Shift+Up or Down). |
| Pad 10 | Zoom the pane, or undo the zoom (Ctrl+Shift+Enter). Hold MOD to move the pane into a floating layer. |
| Pad 12 | Double tap to close the pane (Ctrl+Shift+W). |
| Pad 13 | New tab (Ctrl+Shift+T). Hold MOD for a new session (Ctrl+Shift+N). |
| Knob 1 | Previous or next session, through the sessions of all hosts in sidebar order. Hold MOD to move the current tab to the previous or next session on its own host. |
| Knob 2 | Previous or next tab (Ctrl+Page Up, Ctrl+Page Down). Hold MOD to move the tab left or right. |

The other bank A pads and knobs keep their usual action. Pads 3, 5, 9-13 and knob 2 send the default keys of Rex Rune.
Pad 8, MOD with pad 10, knob 1, and MOD with knob 2 use `scripts/akai-rex`, which calls the `rex` CLI. It controls the Rex Rune client with the label `omarchy` on each host.
Knob 1 keeps the session list of all hosts for 10 s. It skips a host that does not answer in 2 s, or that refuses because remote control is off for it (Rex Rune: Settings → Remote Hosts).
Rex refuses some client actions while you type. Then a knob step does nothing.

The title above each panel shows the active bank (A, B, or C).
The MPD218 sends no message when you select a bank. Help updates when you press a pad or turn a knob.
Until you turn a knob, help shows knob bank A.

### Knobs

| Knob | Bank A: navigate | Bank B: audio and display |
| --- | --- | --- |
| 1 | Focus the previous or next window (CC3) | Display brightness (CC16) |
| 2 | Move the window to the previous or next place. Hold MOD to move it directly between monitors (CC9). | Night light, 3000 K to 6500 K; the top is off (CC17) |
| 3 | Previous or next workspace on the active screen (CC12) | Previous or next theme; the OSD shows the theme name (CC18) |
| 4 | Opacity of the focused window, 30% to 100% (CC13) | Previous or next track (CC19) |
| 5 | LG TV volume and live level (CC14) | Microphone volume, with the volume OSD (CC20) |
| 6 | Volume, window selection in the ring, or Spotify seek with pad 16 (CC15) | Volume (CC21) |

### Bank A: Godot template games

Select bank A for the pads and knobs. Focus the game and press A7. The lock sends bank A to that game. Banks B and C keep their desktop actions.
Each game sends its own layout, and it changes the layout with the scene. A4 shows the layout. The pads in the layout have lights.
The router keeps only these two pads:

| Control | Action |
| --- | --- |
| Pad 4 | Show the layout of the game. |
| Pad 7 | Release the lock. |

The game writes the layout to `$XDG_RUNTIME_DIR/akai-game-<sha256 of the game name>.layout`, next to its endpoint file:
`{"name": "Survivors", "knobs": {"6": "Game volume"}, "pads": {"3": "BUG|REPORT"}}`. A `|` starts a new line.
In a game, call `Akai.show_controls(owner, knobs, pads)` and `Akai.hide_controls(owner)` (`autoload/akai.gd` in the template).
`akai-layout --game <layout> <folder>` (`docs/make-layout.py`) draws the pictures for the overlay.

### Bank A: Slipstream

Select bank A for the pads and knobs. Focus the game and press A7. Press A4 for the layout.
Hold A3 to dive downhill. Release it uphill. Press A1 to restore all six defaults.
Press A9 to pause or resume.
Turn a knob or press F1 to compare the live values with the values at course start.
Each knob sends an absolute position.

| Knob | Control | Default | MIDI |
| --- | --- | --- | --- |
| 1 (CC3) | Air resistance above 15 m/s | 1.17 | 25 |
| 2 (CC9) | Gravity on the rail and in normal jumps | 13.23 m/s² | 80 |
| 3 (CC12) | Gravity in jumps from gold ramps | 5.27 m/s² | 55 |
| 4 (CC13) | Gravity multiplier while you hold Space | 4.225 | 86 |
| 5 (CC14) | Speed boost on perfect contact | 2.34 m/s | 100 |
| 6 (CC15) | Angle tolerance for perfect contact | 21.1° | 90 |

The script writes all six positions to `$XDG_RUNTIME_DIR/akai-slipstream`. New courses use the same positions until logout.

## Dictation and language

Pad 1 starts Superwhisper (`superwhisper start`) on press and stops it (`superwhisper stop`) on release.
The pad is dark while you hold it.
After the text is pasted, the script presses Enter if the "enter" setting is on. This is the same setting as the toggle in the Omarchy bar (`klim-dictate status`).
Pad 2 changes the Superwhisper language. The script `superwhisper-kb-sync` then sets the mode to match.
The keyboard layout is separate. Change it with Super+Right Shift, Alt+Right Shift or the keyboard icon in the bar.
If Superwhisper is still loading, a press can fail with "Not ready: warming". Press again after a moment.

## Knob behavior

The knobs send absolute values, not relative steps.
The script treats a rising value as clockwise and a falling value as counter-clockwise.
One move needs `STEP` clicks (3 by default). A full turn of a knob gives about 40 moves. Change `STEP` at the top of `bin/akai-focus`.
When a knob reaches an end stop, it sends no more events. Turn it back to go the other way.

Set both banks to A. Hold the Spotify pad (16) and turn knob 6 to move through the current track.
Each click moves two seconds. Turn clockwise to go forward or counterclockwise to go back.
The desktop OSD shows the target time. Release the pad to restore volume control. Tap the pad to open Spotify.

Knob 5 in bank A sends two or three volume presses per step to the LG TV at `192.168.0.176`.
On the SDK-A802 ARC extractor, this alternates 4- and 6-point steps for an average of 5 percentage points per step.
The desktop OSD shows the new ARC volume at once, and then the level that the soundbar reports.
The TV script `webos/70-arc-volume` accepts the presses from `192.168.0.190` on UDP port `41218` and sends them through HDMI-CEC.
HDMI-CEC sends about nine presses (18 points) each second. The TV keeps three presses at most, so the volume stops about half a second after the knob.
A very fast turn thus changes the volume less than a slow turn. For a large change, continue to turn the knob.
If no ARC device answers, the script sends TV remote buttons. The OSD then shows the direction and any adjustable level from the TV.
For this control, install Node.js 22.4 or later. Save the TV SSAP client key in `~/.local/state/akai-tv-key` with mode `600`.
For an external ARC device, enable SIMPLINK (HDMI-CEC) on the TV. The device must support CEC volume control.

Knob 6 of bank A (when the ring is closed) and knob 6 of bank B change the volume relative to its last position, so it does not make the volume jump.
The script adds the clicks that arrive during a volume command, so a fast turn goes directly to the last level.
The microphone, brightness, night light, opacity and Spotify seek knobs do the same.

Knob 1 goes through the visible windows in a fixed order: screen by screen from left to right, then window by window from left to right and top to bottom. Clockwise goes to the next window and counter-clockwise to the previous one. It continues on the next screen and stops at the first and the last window.
Knob 2 uses the same order. It swaps the focused window with the previous or next window, also across screens. At the first or last window it moves the window to the screen on that side, also when that screen has no windows. Hyprland does not swap a fullscreen window.

Set both banks to A. Hold MOD (pad 6) and turn knob 2 clockwise for the right monitor.
Turn it counterclockwise for the left monitor. No windows swap places. Release MOD to restore the usual action.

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

1. Hold pad 8. A ring of all open windows appears on the focused screen.
2. Turn knob 6 to select a window. The selected tile is larger and has a blue border.
3. Release pad 8 to focus the selected window. If you release it within 0.3 s, the ring stays open. Press pad 8 again to focus.
4. Double tap pad 12 to close the selected window. The ring stays open.

The ring shows windows, not applications.
The overlay is a separate Quickshell window (`akai-ring/shell.qml`).
It does not take mouse input or keyboard focus. There is no cancel action.

## Files

| File | Purpose |
| --- | --- |
| `bin/akai-focus` | Main script. It reads MIDI events with `aseqdump`, runs the actions and sets the pad lights. |
| `akai-ring/shell.qml` | Quickshell overlay for the window ring. |
| `docs/make-layout.py` | Writes `docs/layout.svg` (the three knob banks and the pads, like the MPD218 front panel). It fails when the pads differ from the pads that `bin/akai-focus` handles. |
| `docs/make-images.sh` | Runs `make-layout.py`, then cuts the pictures of the panels for the overlay out of `docs/layout.svg` into `~/.config/akai-ring`. `install.sh` runs it. Run it after you change a pad, a knob, or a label. |
| `akai-ring/help.qml` | The overlay reads `$XDG_RUNTIME_DIR/akai-bank`. The first digit selects pads and the second selects knobs. 1 = A, 2 = B, 3 = C, 4 = Rex Rune, 5 = Slipstream, 6 = Godot game (the pictures in `$XDG_RUNTIME_DIR/akai-help`). `off` hides the overlay. |
| `scripts/rex-terminal` | Opens the Rex Rune terminal for a window's directory (pad 13). |
| `scripts/akai-rex` | Rex actions for the locked layout: session, tab move, float, and the next pane that waits for you. |
| `scripts/akai-hue` | Philips Hue client for bank C. `bin/akai-focus` starts it and sends it the pad and knob events. |
| `scripts/keyboard-layout-next` | Switches the keyboard layout, Swedish and US. |
| `scripts/keyboard-layout-sync` | Keeps all keyboards on the same layout. |
| `scripts/superwhisper-language-next` | Switches the dictation language, Swedish and English (pad 2). |
| `scripts/superwhisper-kb-sync` | Sets the Superwhisper mode from the language. |
| `scripts/klim-dictate` | Holds the "enter after dictation" setting (pad 3) and dictates with the KLIM microphone. |
| `plugins/klim-dictate/` | Omarchy bar widget for the klim-dictate settings. |
| `plugins/keyboard-layout/` | Omarchy bar widget that shows and changes the keyboard layout. |
| `plugins/voice-language/` | Omarchy bar widget that shows and changes the dictation language. |
| `systemd/` | User units for `klim-dictate` and `superwhisper-kb-sync`. |
| `install.sh` | Copies the files to their run locations, enables the units and adds the autostart lines. |

## Setup

Requirements: Hyprland (Lua config), Quickshell, Omarchy, Superwhisper, Rex, `aseqdump` and `amidi` (alsa-utils), `jq`, `pactl`, `busctl`, `wtype` and `parec`.
The MPD218 must use its default controller and note numbers (preset 1).

1. Run `./install.sh`. It enables the user units and replaces the old Hyprland startup command for `akai-focus`.
2. Add the plugin `davve.klim-dictate` to the bar in `~/.config/omarchy/shell.json` (optional, for the bar toggle).
3. After the first installation or the change from Hyprland startup, log out and log in again.

The `akai-focus.service` user unit starts at desktop login. If the controller process exits, systemd restarts it after two seconds.
Use `systemctl --user status akai-focus` to check the service. For the log, use `journalctl --user -u akai-focus`.

After a change, run `./install.sh` again. It restarts the active service.

## Pad banks

Press PAD BANK to select a bank. The computer cannot select a bank.

### Pads, bank C

Bank C controls the Philips Hue lights.

```
| 13 ROOM 1    | 14 ROOM 2    | 15 ROOM 3    | 16 ROOM 4    |
| 9 COZY       | 10 ROOM 5    | 11 ROOM 6    | 12 ROOM 7    |
| 5 BRIGHT     | 6 RELAX      | 7 NIGHT      | 8 NEXT SCENE |
| 1 ALL OFF    | 2 DIMMER     | 3 BRIGHTER   | 4 HELP       |
```

| Pad (note) | Action |
| --- | --- |
| 1 (68) | Turn off all lights in the home. |
| 2, 3 (69, 70) | Decrease or increase the brightness of the selected room by 10%. The lowest level is 1%. If the room is off, pad 3 turns it on at 10%. |
| 4 (71) | Hold it to show help. Tap it to keep help open. Tap it again to close help. |
| 5, 6, 7 (72, 73, 74) | Set the selected room to bright white, dim warm white, or the lowest warm white. |
| 8 (75) | Go to the next Hue scene of the selected room. |
| 9 (76) | Start the Hue scene "Cozy" of the selected room: full brightness, warm white (2700 K). If the room does not have this scene, the script creates it. You can change the scene in the Hue app. |
| 13-16, 10-12 (80-83, 77-79) | Turn the room on or off, and select it for the knobs and for pads 2, 3 and 5 to 9. |

| Knob | Action |
| --- | --- |
| 1 (CC22) | Brightness of the selected room, 1% to 100%. The knob position is the brightness. If the room is off, it turns on. |
| 2 (CC23) | White temperature, 2000 K to 6500 K. The knob position is the temperature. |
| 3 (CC24) | Color. The knob position is the color. |

Each change shows the room on the OSD: the brightness and the white temperature or the color.
The brightness is the average of the lamps that are on. If the lamps have different colors, for example in a scene, the OSD shows "mixed colors".

The rooms are the first seven rooms of the Hue app, in alphabetical order. Help shows their names.
Before the first room press, the selected room is the first room that is on.

To connect the bridge, press any bank C pad except pad 4. Then press the button on the Hue bridge in 60 seconds.
The script saves the key in `~/.local/state/akai-hue-key` with mode `600`. To connect again, delete this file and restart the service.
The bridge address is `ecb5fa8209c9.local`. If you replace the bridge, change it in `scripts/akai-hue`.

## Pad lights

The pads have red backlights. You can switch them on and off from the computer.
You cannot change the color or the brightness. The knobs have no lights.

| Action | MIDI message (channel 10) |
| --- | --- |
| Pad on | Note on, note 36 to 51, any velocity above 0 |
| Pad off | Note off, same note |

Test results for pads 13 to 16 of bank A (the other pads were not tested):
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
| Pad 1 (A and B) | Dictation is recording (you hold the pad) |
| Pad 2 | The dictation language is Swedish |
| Pad 3 (A) | "Enter after dictation" is on |
| Pad 1 (A, Slipstream) | The reset pad is available. The light goes off when you press it. |
| Pad 3 (A, Slipstream) | You hold the pad to dive. |
| Bank A (Godot game) | The pads in the layout of the game, A4 and A7 have lights. A pad in the layout goes dark while you hold it. |
| Pad 7 (A) | Bank A is locked on a window |
| Pad 4 (A, B, C) | The light stays on until you press the pad. It comes on again when you release it. |
| Pad 14, 15, 16 (A) | A browser, Discord or Spotify window is open |
| Pad 10 (A) | A media player is playing |
| Pad 1 (C) | A light in one of the rooms is on |
| Pads 10 to 16 (C) | A light in the room is on. The script reads the bridge every 5 seconds. |
| All other used pads | Always |

A background loop checks the state every 2 seconds. Pad presses update the lights at once.
The script sets the lights again each time it starts or the MPD218 reconnects.

## Find the numbers for other controls

Run `aseqdump -p MPD218` and press a pad or turn a knob.
The output shows the note number or the controller number.
Add the number to the `case` statements in `bin/akai-focus`.

## Virtual MPD218

The **Pad** page of Mainframe (`../mainframe`, `pad.js`) sends the same MIDI events to `aseqdump` as the MPD218.
It uses the notes of the device. Its knobs send on channel 16, so the script keeps their last positions apart from the real knobs.
The script writes the light messages to `$XDG_RUNTIME_DIR/akai-lights`. The page also reads `akai-lock` and the overlay pictures in `~/.config/akai-ring`.
If you change these files or the position of a pad or a knob in `docs/make-layout.py`, also change `pad.js` in Mainframe.

## Known limits

- The script waits for the MPD218. If it is not connected, the script tries again every 2 seconds.
- The ring does not follow the Omarchy theme.
- Knob bank B has no agent function. Bank B pad keys go to whichever window has focus.
- The pad lights are red only, with no brightness control.
