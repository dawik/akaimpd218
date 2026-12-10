// Fullscreen picture of the two knob banks and the pads, for akai-focus, laid out like the MPD218 (knobs left, pads right).
// $XDG_RUNTIME_DIR/akai-bank holds "<knob bank>" (1 to 2; 0 = not known). The MPD218 sends no knob
// bank message, so both knob banks show; the bank of the last turned knob is bright and the other is dim.
// docs/make-images.sh cuts pads.svg and knobs-A/B.svg out of docs/layout.svg.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  FileView { id: bankFile; path: Quickshell.env("XDG_RUNTIME_DIR") + "/akai-bank"; blockLoading: true }

  PanelWindow {
    id: win
    readonly property var banks: (bankFile.text() || "0").trim().split(" ").map(Number)
    readonly property string dir: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/"
    // the pictures are 240 x 452 (knobs) and 452 x 452 (pads) units, with a gap of 12 between knob banks and 24 before the pads
    readonly property real k: Math.min((width - 96) / (2 * 240 + 12 + 24 + 452), (height - 96) / 452)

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
      width: (2 * 240 + 12 + 24 + 452) * win.k
      height: 452 * win.k

      Repeater {
        model: 2
        Image {
          x: index * (240 + 12) * win.k
          width: 240 * win.k; height: 452 * win.k
          sourceSize: Qt.size(width, height)
          opacity: win.banks[0] === 0 || win.banks[0] === index + 1 ? 1 : 0.35
          source: win.dir + "knobs-" + "ABC".charAt(index) + ".svg"
        }
      }
      Image {
        x: (2 * 240 + 12 + 24) * win.k
        width: 452 * win.k; height: 452 * win.k
        sourceSize: Qt.size(width, height)
        source: win.dir + "pads.svg"
      }
    }
  }
}
