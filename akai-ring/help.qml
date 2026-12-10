// Fullscreen picture of the knob bank and the pad bank in use, for akai-focus, laid out like the MPD218 (knobs left, pads right).
// $XDG_RUNTIME_DIR/akai-bank holds "<pad bank> <knob bank>" (1 to 3; knob bank 0 = not known). The MPD218 sends no knob
// bank message, so all three knob banks show; the bank of the last turned knob is bright and the others are dim.
// install.sh cuts pads-A/B/C.svg and knobs-A/B/C.svg out of docs/layout.svg.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  FileView { id: bankFile; path: Quickshell.env("XDG_RUNTIME_DIR") + "/akai-bank"; blockLoading: true }

  PanelWindow {
    id: win
    readonly property var banks: (bankFile.text() || "1 0").trim().split(" ").map(Number)
    readonly property string dir: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/"
    // the pictures are 240 x 452 (knobs) and 452 x 452 (pads) units, with a gap of 12 between knob banks and 24 before the pads
    readonly property real k: Math.min((width - 96) / (3 * 240 + 2 * 12 + 24 + 452), (height - 96) / 452)

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle { anchors.fill: parent; color: "#ee000000" }

    Item {
      anchors.centerIn: parent
      width: (3 * 240 + 2 * 12 + 24 + 452) * win.k
      height: 452 * win.k

      Repeater {
        model: 3
        Image {
          x: index * (240 + 12) * win.k
          width: 240 * win.k; height: 452 * win.k
          sourceSize: Qt.size(width, height)
          opacity: win.banks[1] === 0 || win.banks[1] === index + 1 ? 1 : 0.35
          source: win.dir + "knobs-" + "ABC".charAt(index) + ".svg"
        }
      }
      Image {
        x: (3 * 240 + 2 * 12 + 24) * win.k
        width: 452 * win.k; height: 452 * win.k
        sourceSize: Qt.size(width, height)
        source: win.dir + "pads-" + "ABC".charAt(win.banks[0] - 1) + ".svg"
      }
    }
  }
}
