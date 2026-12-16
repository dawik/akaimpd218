#!/usr/bin/env python3
"""Write docs/layout.svg with the knobs on the left and the pads on the right.
Run it from the repository root: python3 docs/make-layout.py
docs/make-images.sh cuts the single panels out of the picture with the fixed positions below (TOP, KNOBS_X, PADS_X, SIZE).
It fails when the pads below differ from the pads that bin/akai-focus handles."""
import re
import sys
from html import escape

COLORS = dict(voice="#e5484d", win="#3e63dd", app="#30a46c", media="#f5a524", sys="#8e4ec6", agent="#12a594", rex="#e5732e", game="#1f8a9e", off="#222")
NAMES = dict(voice="Voice", win="Windows", app="Apps", media="Media and audio", sys="System", agent="Agent", rex="Rex (locked)", game="Game (locked)", off="Not used")

# Pads from the top row (pads 13-16) to the bottom row (pads 1-4); None = not used.
PADS = {"A": [[("TERM", "app"), ("BROWSER", "app"), ("DISCORD / IRSSI|MOD: irssi", "app"), ("SPOTIFY", "app")],
              [("PREVIOUS", "media"), ("PLAY/PAUSE", "media"), ("NEXT", "media"), ("CLOSE x2", "win")],
              [("QUAKE", "win"), ("MOD", "win"), ("LOCK", "rex"), ("RING", "win")],
              [("TALK", "voice"), ("LANG", "voice"), ("ENTER", "voice"), ("HELP", "sys")]],
        "B": [[("TEST", "agent"), ("DIFF", "agent"), ("COMMIT x2", "agent"), ("PUSH x2", "agent")],
              [("SCROLL UP", "sys"), ("SCROLL DOWN", "sys"), ("BACKGROUND", "sys"), ("SCREENSAVER", "sys")],
              [("NEW", "agent"), ("COMPACT", "agent"), ("CONTINUE", "agent"), ("STOP", "win")],
              [("TALK+SEND", "voice"), ("YES", "agent"), ("NO", "agent"), ("HELP", "sys")]],
        "C": [[None] * 4 for _ in range(3)] + [[None, None, None, ("HELP", "sys")]],
        # Bank A while pad 7 locks it on Rex Rune (lock_pad in bin/akai-focus). Not checked against the script.
        "R": [[("NEW TAB|MOD: session", "rex"), ("BROWSER", "app"), ("DISCORD / IRSSI|MOD: irssi", "app"), ("SPOTIFY", "app")],
              [("PROMPT UP", "rex"), ("ZOOM PANE|MOD: float", "rex"), ("PROMPT DOWN", "rex"), ("CLOSE PANE|x2", "rex")],
              [("PALETTE", "rex"), ("MOD", "win"), ("UNLOCK", "rex"), ("NEEDS YOU", "rex")],
              [("TALK", "voice"), ("LANG", "voice"), ("SIDEBAR", "rex"), ("HELP", "sys")]]}
PADS["S"] = [row.copy() for row in PADS["A"]]
PADS["S"][2][2] = ("UNLOCK", "rex")
PADS["S"][3][0] = ("RESET ALL", "sys")
PADS["S"][3][2] = ("HOLD TO|DIVE", "sys")
# Bank A while locked on a template game: the tuning console (autoload/tuning.gd in the template). Not checked against the script.
PADS["G"] = [[("PREV|ENTITY", "game"), ("NEXT|ENTITY", "game"), ("RESET|CATEGORY", "game"), ("SAVE|VALUES", "game")],
             [None] * 4,
             [("NEXT|VALUES", "game"), ("HOLD:|FINE", "game"), ("UNLOCK", "rex"), ("SHOW / HIDE|CONSOLE", "game")],
             [("SLOW|MOTION", "game"), None, ("BUG REPORT|DEV", "sys"), ("HELP", "sys")]]
# Bank A while locked on The Last Foundry (Rush2). The game reads these pads. Not checked against the script.
PADS["F"] = [[("PREV|TARGET", "game"), ("NEXT|TARGET", "game"), ("RESET|CATEGORY", "game"), ("SAVE|BALANCE", "game")],
             [None] * 4,
             [("NEXT|VALUES", "game"), ("HOLD:|FINE", "game"), ("UNLOCK", "rex"), ("SHOW / HIDE|CONSOLE", "game")],
             [("SLOW|MOTION", "game"), ("REPLAY WAVE|HOLD: RESTART", "game"), ("BUG REPORT|DEV", "sys"), ("HELP", "sys")]]
press = open("bin/akai-focus").read().split("$kind == on", 1)[1].split("esac", 1)[0]
handled = {int(n) for arm in re.findall(r"^\s+([0-9|]+)\)", press, re.M) for n in arm.split("|")}
shown = {first + (3 - r) * 4 + c for bank, first in (("A", 36), ("B", 52), ("C", 68)) for r, row in enumerate(PADS[bank]) for c, p in enumerate(row) if p}
if handled != shown:
    sys.exit(f"bin/akai-focus and PADS differ. Only in akai-focus: {sorted(handled - shown)}. Only in PADS: {sorted(shown - handled)}.")
# Knobs by the number printed on the MPD218: 1 and 2 are at the top, 5 and 6 at the bottom.
KNOBS = {
    "A": {1: "Focus window|prev/next", 2: "Move window|MOD: next screen", 3: "Workspace|active screen", 4: "Opacity|focused window", 5: "TV volume|Live level", 6: "Volume|ring: pick|Spotify: seek"},
    "B": {1: "Brightness", 2: "Night light", 3: "Theme|prev/next", 4: "Prev / next|track", 5: "Mic volume", 6: "Volume"},
    "C": {},
    "G": {1: "Category", 2: "Entity", 3: "Game speed|0-200%", 4: "Value 1|A5: next set", 5: "Value 2|A5: next set", 6: "Value 3|no console:|game volume"},
    "F": {1: "Category", 2: "Target", 3: "Game speed|0-200%", 4: "Value 1|A5: next set", 5: "Value 2|A5: next set", 6: "Value 3|A5: next set"},
    "S": {1: "Air resistance|above 15 m/s", 2: "Gravity|normal jumps", 3: "Gravity|gold ramps", 4: "Dive strength|Space", 5: "Speed boost|perfect contact", 6: "Angle tolerance|perfect contact"},
    "R": {1: "Rex session|all hosts|MOD: move tab", 2: "Rex tab|MOD: move tab", 3: "Workspace|active screen", 4: "Opacity|focused window", 5: "TV volume|Live level", 6: "Volume|Spotify: seek"},
}
TITLES = dict(A="BANK A", B="BANK B", C="BANK C", R="A: LOCKED REX", S="A: SLIPSTREAM", G="A: GAME", F="A: LAST FOUNDRY")

TOP, SIZE = 90, 452  # first row y, panel size
KNOBS_X = {"A": 30, "B": 282, "C": 534, "R": 2232, "S": 2966, "G": 3700, "F": 4434}
PADS_X = {"A": 798, "B": 1274, "C": 1750, "R": 2484, "S": 3218, "G": 3952, "F": 4686}
W, H = PADS_X["F"] + SIZE + 30, TOP + SIZE + 110
out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="sans-serif">',
       f'<rect width="{W}" height="{H}" fill="#161616"/>']


def text(x, y, s, size=12, fill="#fff", anchor="middle", weight="bold"):
    out.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{escape(s)}</text>')


text(30, 40, "Akai MPD218 layout", 26, "#eee", "start")
for bank, kx in KNOBS_X.items():
    text(kx + 120, TOP - 12, f"KNOB {TITLES[bank]}", 15 if bank in ("R", "S", "F") else 22)
    out.append(f'<rect x="{kx}" y="{TOP}" width="240" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    for n in range(1, 7):  # knob n: column (n-1)%2, row (n-1)//2 counted from the top
        cx = kx + 66 + (n - 1) % 2 * 108
        cy = TOP + 72 + (n - 1) // 2 * 140
        label = KNOBS[bank].get(n)
        edge, tick = ("#666", "#eee") if label else ("#333", "#444")
        out.append(f'<circle cx="{cx}" cy="{cy}" r="32" fill="#242424" stroke="{edge}" stroke-width="3"/>')
        out.append(f'<circle cx="{cx}" cy="{cy}" r="22" fill="#171717"/>')
        out.append(f'<line x1="{cx}" y1="{cy}" x2="{cx + 11}" y2="{cy - 18}" stroke="{tick}" stroke-width="4" stroke-linecap="round"/>')
        for i, line in enumerate((label or "").split("|")):
            text(cx, cy + 54 + i * 14, line, 11)
for bank, px in PADS_X.items():
    text(px + SIZE // 2, TOP - 12, f"PAD {TITLES[bank]}", 22)
    out.append(f'<rect x="{px}" y="{TOP}" width="{SIZE}" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    for row, pads in enumerate(PADS[bank]):
        for col, pad in enumerate(pads):
            x, y = px + 16 + col * 108, TOP + 16 + row * 108
            fill = COLORS[pad[1]] if pad else "#222"
            out.append(f'<rect x="{x}" y="{y}" width="96" height="96" rx="8" fill="{fill}"/>')
            for i, line in enumerate(pad[0].split("|") if pad else []):
                text(x + 48, y + 53 + (i - (pad[0].count("|")) / 2) * 16, line, 12 if len(line) <= 9 else 11)
ly = TOP + SIZE + 20
for i, (k, v) in enumerate(NAMES.items()):
    x, y = 30 + i % 3 * 200, ly + i // 3 * 30
    out.append(f'<rect x="{x}" y="{y}" width="20" height="20" rx="5" fill="{COLORS[k]}"/>')
    text(x + 28, y + 15, v, 13, "#eee", "start", "normal")
out.append("</svg>")
open("docs/layout.svg", "w").write("\n".join(out))
