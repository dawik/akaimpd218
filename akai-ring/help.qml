import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  // The digits select the pads and knobs. Layouts 4 to 7 use bank A.
  readonly property string layouts: "ABCRSGF"
  id: root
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
    visible: mode !== "off"
    readonly property string dir: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/"
    readonly property real k: Math.min((width - 96) / (240 + 24 + 452), (height - 96) / 492)

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle { anchors.fill: parent; color: "#ee000000" }

    Row {
      anchors.centerIn: parent
      spacing: 24 * win.k
      Image {
        width: 240 * win.k; height: 492 * win.k
        sourceSize: Qt.size(width, height)
        source: win.visible ? win.dir + "knobs-" + root.layouts[win.mode[1] - 1] + ".svg" : ""
      }
      Image {
        width: 452 * win.k; height: 492 * win.k
        sourceSize: Qt.size(width, height)
        source: win.visible ? win.dir + "pads-" + root.layouts[win.mode[0] - 1] + ".svg" : ""
      }
    }
  }
}
