#!/usr/bin/env python3
"""Writes docs/layout.svg: for each bank, the knobs (left) and the pads (right) like the MPD218 front panel.
Run it from the repository root: python3 docs/make-layout.py
docs/make-images.sh cuts the single banks out of the picture with the fixed positions below (ROW, KNOBS, PADS).
It fails when the pads below differ from the pads that bin/akai-focus handles."""
import re
import sys
from html import escape

COLORS = dict(voice="#e5484d", win="#3e63dd", app="#30a46c", media="#f5a524", sys="#8e4ec6", off="#222")
NAMES = dict(voice="Voice", win="Windows", app="Apps", media="Media and audio", sys="System", off="Not used")

# Pads from the top row (pads 13-16) to the bottom row (pads 1-4); None = not used.
PADS = {
    "A": [[("TERM", "app"), ("BROWSER", "app"), ("DISCORD", "app"), ("SPOTIFY", "app")],
          [("QUAKE", "win"), None, ("RING", "win"), ("CLOSE x2", "win")],
          [("LAYOUT", "win"), None, None, None],
          [("TALK", "voice"), ("LANG", "voice"), ("ENTER", "voice"), ("HELP", "sys")]],
    "B": [[None, None, None, ("SCREENSAVER", "sys")],
          [None, None, ("BACKGROUND", "sys"), None],
          [None, None, None, None],
          [("PREVIOUS", "media"), ("PLAY/PAUSE", "media"), ("NEXT", "media"), ("HELP", "sys")]],
    "C": [[None] * 4, [None] * 4, [None] * 4, [None, None, None, ("HELP", "sys")]],
}
# Compare the pads above with the notes in the pad-press case of bin/akai-focus.
press = open("bin/akai-focus").read().split("$kind == on", 1)[1].split("esac", 1)[0]
handled = {int(n) for arm in re.findall(r"^\s+([0-9|]+)\)", press, re.M) for n in arm.split("|")}
shown = {base + (3 - r) * 4 + c for bank, base in zip("ABC", (36, 52, 68)) for r, row in enumerate(PADS[bank]) for c, p in enumerate(row) if p}
if handled != shown:
    sys.exit(f"bin/akai-focus and PADS differ. Only in akai-focus: {sorted(handled - shown)}. Only in PADS: {sorted(shown - handled)}.")
# Knobs by the number printed on the MPD218: 1 and 2 are at the top, 5 and 6 at the bottom.
KNOBS = {
    "A": {1: "Focus window|prev/next", 2: "Move window|prev/next", 3: "Workspace|active screen", 6: "Volume|ring: pick"},
    "B": {1: "Brightness", 4: "Prev / next|track", 5: "Volume", 6: "Mic volume"},
}

ROW, TOP, KNOBS_X, PADS_X, SIZE = 500, 90, 30, 294, 452  # row spacing, first row y, panel x positions, panel size
W, H = 776, TOP + 3 * ROW + 60
out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="sans-serif">',
       f'<rect width="{W}" height="{H}" fill="#161616"/>']


def text(x, y, s, size=12, fill="#fff", anchor="middle", weight="bold"):
    out.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{escape(s)}</text>')


text(30, 40, "Akai MPD218 layout", 26, "#eee", "start")
for r, bank in enumerate("ABC"):
    y0 = TOP + r * ROW
    text(30, y0 - 12, f"Bank {bank}", 16, "#aaa", "start")
    out.append(f'<rect x="{KNOBS_X}" y="{y0}" width="240" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    out.append(f'<rect x="{PADS_X}" y="{y0}" width="{SIZE}" height="{SIZE}" rx="14" fill="#0c0c0c"/>')
    for n in range(1, 7):  # knob n: column (n-1)%2, row (n-1)//2 counted from the top
        cx = KNOBS_X + 66 + (n - 1) % 2 * 108
        cy = y0 + 72 + (n - 1) // 2 * 140
        label = KNOBS.get(bank, {}).get(n)
        edge, tick = ("#666", "#eee") if label else ("#333", "#444")
        out.append(f'<circle cx="{cx}" cy="{cy}" r="32" fill="#242424" stroke="{edge}" stroke-width="3"/>')
        out.append(f'<circle cx="{cx}" cy="{cy}" r="22" fill="#171717"/>')
        out.append(f'<line x1="{cx}" y1="{cy}" x2="{cx + 11}" y2="{cy - 18}" stroke="{tick}" stroke-width="4" stroke-linecap="round"/>')
        for i, line in enumerate((label or "").split("|")):
            text(cx, cy + 54 + i * 14, line, 11)
    for row, pads in enumerate(PADS[bank]):
        for col, pad in enumerate(pads):
            x, y = PADS_X + 16 + col * 108, y0 + 16 + row * 108
            fill = COLORS[pad[1]] if pad else "#222"
            out.append(f'<rect x="{x}" y="{y}" width="96" height="96" rx="8" fill="{fill}"/>')
            if pad:
                text(x + 48, y + 53, pad[0], 12 if len(pad[0]) <= 9 else 11)
ly = TOP + 3 * ROW - 20
for i, (k, v) in enumerate(NAMES.items()):
    x, y = 30 + i % 3 * 200, ly + i // 3 * 30
    out.append(f'<rect x="{x}" y="{y}" width="20" height="20" rx="5" fill="{COLORS[k]}"/>')
    text(x + 28, y + 15, v, 13, "#eee", "start", "normal")
out.append("</svg>")
open("docs/layout.svg", "w").write("\n".join(out))
