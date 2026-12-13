// The MPD218 sends no bank selection message. Highlight the bank of the last knob event.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  // "off" (or an empty file while it is written) hides the picture; a knob bank number shows it. The window stays loaded, so it shows at once.
  FileView {
    id: bankFile
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/akai-bank"
    blockLoading: true
    watchChanges: true
    onFileChanged: reload()
    onLoaded: if (text().trim() !== "") win.mode = text().trim()
  }

  PanelWindow {
    id: win
    property string mode: bankFile.text().trim() || "off"
    readonly property int knobBank: mode === "off" ? 0 : Number(mode)
    visible: mode !== "off"
    readonly property string dir: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/"
    // the pictures are 240 x 452 (knobs) and 452 x 452 (pads) units, with a gap of 12 between knob banks and 24 before and between the pad banks
    readonly property real k: Math.min((width - 96) / (3 * 240 + 24 + 2 * (24 + 452)), (height - 96) / 452)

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
      width: (3 * 240 + 24 + 2 * (24 + 452)) * win.k
      height: 452 * win.k

      Repeater {
        model: 3
        Image {
          x: index * (240 + 12) * win.k
          width: 240 * win.k; height: 452 * win.k
          sourceSize: Qt.size(width, height)
          opacity: win.knobBank === 0 || win.knobBank === index + 1 ? 1 : 0.35
          source: win.dir + "knobs-" + "ABC".charAt(index) + ".svg"
        }
      }
      Repeater {
        model: 2
        Image {
          x: (3 * 240 + 24 + 24 + index * (452 + 24)) * win.k
          width: 452 * win.k; height: 452 * win.k
          sourceSize: Qt.size(width, height)
          source: win.dir + "pads-" + "AB".charAt(index) + ".svg"
        }
      }
    }
  }
}
