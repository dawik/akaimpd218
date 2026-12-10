// Fullscreen picture of the pad bank and the knob bank in use, for akai-focus. It shows while pad 4 is held.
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
    // the pictures are 470 x 330 (pads, bank C 470 x 60) and 156 x 328 (knobs) units, with a gap of 40
    readonly property real k: Math.min((width - 96) / (470 + 40 + 156), (height - 96) / 330)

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
      width: (470 + 40 + 156) * win.k
      height: 330 * win.k

      Image {
        width: 470 * win.k; height: (win.banks[0] === 3 ? 60 : 330) * win.k
        sourceSize: Qt.size(width, height)
        source: win.dir + "pads-" + "ABC".charAt(win.banks[0] - 1) + ".svg"
      }
      Image {
        x: (470 + 40) * win.k
        width: (win.banks[1] === 3 ? 156 : 146) * win.k; height: 328 * win.k
        sourceSize: Qt.size(width, height)
        visible: win.banks[1] > 0
        source: visible ? win.dir + "knobs-" + "ABC".charAt(win.banks[1] - 1) + ".svg" : ""
      }
      Text {
        x: (470 + 40) * win.k
        visible: win.banks[1] === 0
        text: "Turn a knob to show\nits knob bank"
        color: "#aaa"; font.pixelSize: 14 * win.k
      }
    }
  }
}
