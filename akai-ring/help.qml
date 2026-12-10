// Fullscreen picture of the MPD218 layout for akai-focus. It shows while pad 4 is held.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  PanelWindow {
    id: win
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle { anchors.fill: parent; color: "#ee000000" }

    Image {
      anchors.fill: parent
      anchors.margins: 24
      fillMode: Image.PreserveAspectFit
      sourceSize.height: win.height
      source: "file://" + Quickshell.env("HOME") + "/.config/akai-ring/layout.svg"
    }
  }
}
