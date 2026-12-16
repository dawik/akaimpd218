import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  // The digits select the pads and knobs. Layouts 4 to 6 use bank A.
  // G is a locked Godot game: bin/akai-focus draws its pictures in $XDG_RUNTIME_DIR/akai-help at each show.
  readonly property string layouts: "ABCRSG"
  function picture(kind, digit) {
    const name = layouts[digit - 1]
    const dir = name === "G" ? "file://" + Quickshell.env("XDG_RUNTIME_DIR") + "/akai-help/" : win.dir
    return dir + kind + "-" + name + ".svg"
  }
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
        cache: false // the G pictures change with the game
        source: win.visible ? root.picture("knobs", win.mode[1]) : ""
      }
      Image {
        width: 452 * win.k; height: 492 * win.k
        sourceSize: Qt.size(width, height)
        cache: false
        source: win.visible ? root.picture("pads", win.mode[0]) : ""
      }
    }
  }
}
