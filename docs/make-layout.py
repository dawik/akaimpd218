#!/usr/bin/env python3
"""Write docs/layout.svg with the knobs on the left and the pads on the right.
Run it from the repository root: python3 docs/make-layout.py
docs/make-images.sh cuts the single panels out of the picture with the fixed positions below (TOP, KNOBS_X, PADS_X, SIZE).
It fails when the pads below differ from the pads that bin/akai-focus handles.

A locked Godot game writes its own layout (<endpoint>.layout, autoload/akai.gd in the template):
  make-layout.py --game LAYOUT DIR  writes DIR/knobs-G.svg and DIR/pads-G.svg for the help overlay.
  A missing or bad LAYOUT gives the router pads only.

scripts/akai-hue puts the names of the Hue rooms in the bank C picture:
  make-layout.py --hue NAMES DIR  writes DIR/pads-C.svg. NAMES is a JSON list."""
import json
import re
import sys
from html import escape

COLORS = dict(voice="#e5484d", win="#3e63dd", app="#30a46c", media="#f5a524", sys="#8e4ec6", agent="#12a594", rex="#e5732e", game="#1f8a9e", hue="#b8860b", off="#222")
NAMES = dict(voice="Voice", win="Windows", app="Apps", media="Media and audio", sys="System", agent="Agent", rex="Rex (locked)", game="Game (locked)", hue="Hue lights", off="Not used")

# Pads from the top row (pads 13-16) to the bottom row (pads 1-4); None = not used.
PADS = {"A": [[("TERM", "app"), ("BROWSER", "app"), ("DISCORD / IRSSI|MOD: irssi", "app"), ("SPOTIFY", "app")],
              [("PREVIOUS", "media"), ("PLAY/PAUSE", "media"), ("NEXT", "media"), ("CLOSE x2", "win")],
              [("QUAKE", "win"), ("MOD", "win"), ("LOCK", "rex"), ("RING", "win")],
              [("TALK", "voice"), ("LANG", "voice"), ("ENTER|hold: auto-enter", "voice"), ("HELP", "sys")]],
        "B": [[("TEST", "agent"), ("DIFF", "agent"), ("COMMIT x2", "agent"), ("PUSH x2", "agent")],
              [("SCROLL UP", "sys"), ("SCROLL DOWN", "sys"), ("BACKGROUND", "sys"), ("SCREENSAVER", "sys")],
              [("NEW", "agent"), ("COMPACT", "agent"), ("CONTINUE", "agent"), ("STOP", "win")],
              [("TALK+SEND", "voice"), ("YES", "agent"), ("NO", "agent"), ("HELP", "sys")]],
        "C": [[(f"ROOM {n}", "hue") for n in range(1, 5)],
              [("COZY", "hue")] + [(f"ROOM {n}", "hue") for n in range(5, 8)],
              [("BRIGHT", "hue"), ("RELAX", "hue"), ("NIGHT", "hue"), ("NEXT|SCENE", "hue")],
              [("ALL OFF", "hue"), ("DIMMER", "hue"), ("BRIGHTER", "hue"), ("HELP", "sys")]],
        # Bank A while pad 7 locks it on Rex Rune (lock_pad in bin/akai-focus). Not checked against the script.
        "R": [[("NEW TAB|MOD: session", "rex"), ("BROWSER", "app"), ("DISCORD / IRSSI|MOD: irssi", "app"), ("SPOTIFY", "app")],
              [("PROMPT UP", "rex"), ("ZOOM PANE|MOD: float", "rex"), ("PROMPT DOWN", "rex"), ("CLOSE PANE|x2", "rex")],
              [("PALETTE", "rex"), ("MOD", "win"), ("UNLOCK", "rex"), ("NEEDS YOU", "rex")],
              [("TALK", "voice"), ("LANG", "voice"), ("SIDEBAR", "rex"), ("HELP", "sys")]]}
PADS["S"] = [row.copy() for row in PADS["A"]]
PADS["S"][1][0] = ("PAUSE|RESUME", "game")
PADS["S"][2][2] = ("UNLOCK", "rex")
PADS["S"][3][0] = ("RESET ALL", "sys")
PADS["S"][3][2] = ("HOLD TO|DIVE", "sys")
# Knobs by the number printed on the MPD218: 1 and 2 are at the top, 5 and 6 at the bottom.
KNOBS = {
    "A": {1: "Focus window|prev/next", 2: "Move window|MOD: next screen", 3: "Workspace|active screen", 4: "Opacity|focused window", 5: "TV volume|Live level", 6: "Volume|ring: pick|Spotify: seek"},
    "B": {1: "Brightness", 2: "Night light", 3: "Theme|prev/next", 4: "Prev / next|track", 5: "Mic volume", 6: "Volume"},
    "C": {1: "Room brightness", 2: "White|warm / cool", 3: "Color"},
    "S": {1: "Air resistance|above 15 m/s", 2: "Gravity|normal jumps", 3: "Gravity|gold ramps", 4: "Dive strength|Space", 5: "Speed boost|perfect contact", 6: "Angle tolerance|perfect contact"},
    "R": {1: "Rex session|all hosts|MOD: move tab", 2: "Rex tab|MOD: move tab", 3: "Workspace|active screen", 4: "Opacity|focused window", 5: "TV volume|Live level", 6: "Volume|Spotify: seek"},
}
TITLES = dict(A="BANK A", B="BANK B", C="BANK C", R="A: LOCKED REX", S="A: SLIPSTREAM")

TOP, SIZE = 90, 452  # first row y, panel size
KNOBS_X = {"A": 30, "B": 282, "C": 534, "R": 2232, "S": 2966}
PADS_X = {"A": 798, "B": 1274, "C": 1750, "R": 2484, "S": 3218}
out = []


def text(x, y, s, size=12, fill="#fff", anchor="middle", weight="bold"):
    out.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{escape(s)}</text>')


def knob_panel(kx, title, labels):
    text(kx + 120, TOP - 12, f"KNOB {title}", 22 if len(title) <= 8 else 15)
    out.append(f'<rect x="{kx}" y="{TOP}" width="240" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    for n in range(1, 7):  # knob n: column (n-1)%2, row (n-1)//2 counted from the top
        cx = kx + 66 + (n - 1) % 2 * 108
        cy = TOP + 72 + (n - 1) // 2 * 140
        label = labels.get(n)
        edge, tick = ("#666", "#eee") if label else ("#333", "#444")
        out.append(f'<circle cx="{cx}" cy="{cy}" r="32" fill="#242424" stroke="{edge}" stroke-width="3"/>')
        out.append(f'<circle cx="{cx}" cy="{cy}" r="22" fill="#171717"/>')
        out.append(f'<line x1="{cx}" y1="{cy}" x2="{cx + 11}" y2="{cy - 18}" stroke="{tick}" stroke-width="4" stroke-linecap="round"/>')
        for i, line in enumerate((label or "").split("|")):
            text(cx, cy + 54 + i * 14, line, 11)


def pad_panel(px, title, grid):
    text(px + SIZE // 2, TOP - 12, f"PAD {title}", 22 if len(title) <= 20 else 15)
    out.append(f'<rect x="{px}" y="{TOP}" width="{SIZE}" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    for row, pads in enumerate(grid):
        for col, pad in enumerate(pads):
            x, y = px + 16 + col * 108, TOP + 16 + row * 108
            fill = COLORS[pad[1]] if pad else "#222"
            out.append(f'<rect x="{x}" y="{y}" width="96" height="96" rx="8" fill="{fill}"/>')
            for i, line in enumerate(pad[0].split("|") if pad else []):
                text(x + 48, y + 53 + (i - (pad[0].count("|")) / 2) * 16, line, 12 if len(line) <= 9 else 11)


def svg(x, y, w, h):
    return "\n".join([f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x} {y} {w} {h}" width="{w}" height="{h}" font-family="sans-serif">',
                      f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#161616"/>', *out, "</svg>\n"])


def game(path, folder):
    try:
        layout = json.load(open(path))
        knobs = {int(n): str(v) for n, v in layout["knobs"].items() if 1 <= int(n) <= 6}
        pads = {int(n): (str(v), "game") for n, v in layout["pads"].items() if 1 <= int(n) <= 16}
        title = f"A: {str(layout['name']).upper()}"
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        knobs, pads, title = {}, {}, "A: GAME"
    pads[4], pads[7] = ("HELP", "sys"), ("UNLOCK", "rex")  # bin/akai-focus keeps these two pads
    knob_panel(0, title, knobs)
    open(f"{folder}/knobs-G.svg", "w").write(svg(0, 50, 240, 492))
    out.clear()
    pad_panel(0, title, [[pads.get(r * 4 + c + 1) for c in range(4)] for r in range(3, -1, -1)])
    open(f"{folder}/pads-G.svg", "w").write(svg(0, 50, SIZE, 492))


def hue(names, folder):
    names = [name.upper().replace("|", " ") for name in json.loads(names)]
    names = [name if len(name) <= 13 else name[:12] + "…" for name in names]
    pads = [(name, "hue") for name in names] + [None] * (7 - len(names))
    pad_panel(0, TITLES["C"], [pads[:4], PADS["C"][1][:1] + pads[4:], *PADS["C"][2:]])
    open(f"{folder}/pads-C.svg", "w").write(svg(0, 50, SIZE, 492))


if sys.argv[1:2] == ["--game"]:
    game(*sys.argv[2:4])
    sys.exit()
if sys.argv[1:2] == ["--hue"]:
    hue(*sys.argv[2:4])
    sys.exit()

press = open("bin/akai-focus").read().split("$kind == on", 1)[1].split("esac", 1)[0]
handled = {int(n) for arm in re.findall(r"^\s+([0-9|]+)\)", press, re.M) for n in arm.split("|")}
shown = {first + (3 - r) * 4 + c for bank, first in (("A", 36), ("B", 52), ("C", 68)) for r, row in enumerate(PADS[bank]) for c, p in enumerate(row) if p}
if handled != shown:
    sys.exit(f"bin/akai-focus and PADS differ. Only in akai-focus: {sorted(handled - shown)}. Only in PADS: {sorted(shown - handled)}.")

text(30, 40, "Akai MPD218 layout", 26, "#eee", "start")
for bank, kx in KNOBS_X.items():
    knob_panel(kx, TITLES[bank], KNOBS[bank])
for bank, px in PADS_X.items():
    pad_panel(px, TITLES[bank], PADS[bank])
ly = TOP + SIZE + 20
for i, (k, v) in enumerate(NAMES.items()):
    x, y = 30 + i % 3 * 200, ly + i // 3 * 30
    out.append(f'<rect x="{x}" y="{y}" width="20" height="20" rx="5" fill="{COLORS[k]}"/>')
    text(x + 28, y + 15, v, 13, "#eee", "start", "normal")
open("docs/layout.svg", "w").write(svg(0, 0, PADS_X["S"] + SIZE + 30, TOP + SIZE + 110))
