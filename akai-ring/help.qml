// Fullscreen picture of the MPD218 layout for akai-focus. It shows while pad 4 is held.
// $XDG_RUNTIME_DIR/akai-bank holds "<pad bank> <knob bank>" (1 to 3, knob bank 0 = not known); a frame marks them.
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
    // frames in the picture's own units (the SVG is 980 x 1010): pad banks A, B, C and knob banks A, B, C
    readonly property var padFrames: [[24, 88, 470, 330], [504, 88, 470, 330], [24, 418, 470, 60]]
    readonly property var knobFrames: [[504, 466, 146, 328], [656, 466, 146, 328], [808, 466, 156, 328]]

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle { anchors.fill: parent; color: "#ee000000" }

    Image {
      id: pic
      anchors.fill: parent
      anchors.margins: 24
      fillMode: Image.PreserveAspectFit
      sourceSize.height: win.height
      source: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/layout.svg"

      Repeater {
        model: [win.padFrames[win.banks[0] - 1], win.banks[1] > 0 ? win.knobFrames[win.banks[1] - 1] : null]
        delegate: Rectangle {
          required property var modelData
          readonly property real k: pic.paintedWidth / 980
          visible: modelData !== null
          x: (pic.width - pic.paintedWidth) / 2 + (modelData ? modelData[0] : 0) * k
          y: (pic.height - pic.paintedHeight) / 2 + (modelData ? modelData[1] : 0) * k
          width: (modelData ? modelData[2] : 0) * k
          height: (modelData ? modelData[3] : 0) * k
          radius: 12 * k
          color: "transparent"
          border.width: 4
          border.color: "#ffd43b"
        }
      }
    }
  }
}
