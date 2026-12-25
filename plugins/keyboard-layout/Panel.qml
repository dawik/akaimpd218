import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "davve.keyboard-layout"

  property bool swedish: false

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // keyboard-layout-sync keeps all keyboards on the index in this file.
  FileView {
    id: index
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/keyboard-layout-index"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.swedish = text().trim() === "1"
  }

  // The file can be missing when the bar starts at login, so also read it on a layout event.
  Connections {
    target: Hyprland
    function onRawEvent(event) { if (event.name === "activelayout") index.reload() }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰌌"
    labelText: root.swedish ? "SE" : "US"
    tooltipText: root.swedish ? "Keyboard: Swedish (click for US)" : "Keyboard: US (click for Swedish)"
    onPressed: function(b) {
      if (b === Qt.LeftButton) Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/keyboard-layout-next"])
    }
  }
}
