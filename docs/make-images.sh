#!/usr/bin/env bash
# Make all pictures from the current configuration: docs/layout.svg and the overlay pictures in ~/.config/akai-ring.
# make-layout.py fails when the pads in it differ from the pads that bin/akai-focus handles.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 docs/make-layout.py

dir=~/.config/akai-ring
# crop <name> <x y width height>: cut one picture out of docs/layout.svg
crop() {
  sed -e "s|viewBox=\"[^\"]*\" width=\"[^\"]*\" height=\"[^\"]*\"|viewBox=\"$2 $3 $4 $5\" width=\"$4\" height=\"$5\"|" \
      -e 's|<rect width="[0-9]*" height="[0-9]*" fill="#161616"|<rect x="-9999" y="-9999" width="99999" height="99999" fill="#161616"|' \
      docs/layout.svg | install -Dm644 /dev/stdin "$dir/$1.svg"
}
# The positions are in docs/make-layout.py (TOP, KNOBS_X, PADS_X, SIZE)
crop knobs-A 30 90 240 452;  crop knobs-B 282 90 240 452;  crop knobs-C 534 90 240 452
crop pads-A 798 90 452 452;  crop pads-B 1274 90 452 452;  crop pads-C 1750 90 452 452
# Delete obsolete pictures.
for f in "$dir"/*.svg; do
  case $(basename "$f") in pads-[ABC].svg|knobs-[ABC].svg) ;; *) rm -f "$f" ;; esac
done
