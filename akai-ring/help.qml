// Fullscreen picture of the knob bank and the pad bank in use, for akai-focus, laid out like the MPD218 (knobs left, pads right).
// $XDG_RUNTIME_DIR/akai-bank holds "<pad bank> <knob bank>" (1 to 3; knob bank 0 = not known).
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
    // the pictures are 240 x 452 (knobs) and 452 x 452 (pads) units, with a gap of 24
    readonly property real k: Math.min((width - 96) / (240 + 24 + 452), (height - 96) / 452)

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
      width: (240 + 24 + 452) * win.k
      height: 452 * win.k

      Image {
        width: 240 * win.k; height: 452 * win.k
        sourceSize: Qt.size(width, height)
        visible: win.banks[1] > 0
        source: visible ? win.dir + "knobs-" + "ABC".charAt(win.banks[1] - 1) + ".svg" : ""
      }
      Text {
        visible: win.banks[1] === 0
        width: 240 * win.k
        horizontalAlignment: Text.AlignHCenter
        text: "Turn a knob to show\nits knob bank"
        color: "#aaa"; font.pixelSize: 14 * win.k
      }
      Image {
        x: (240 + 24) * win.k
        width: 452 * win.k; height: 452 * win.k
        sourceSize: Qt.size(width, height)
        source: win.dir + "pads-" + "ABC".charAt(win.banks[0] - 1) + ".svg"
      }
    }
  }
}
