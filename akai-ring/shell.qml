// Circular window selector for akai-focus. Reads the window list and the selected
// index from $XDG_RUNTIME_DIR/akai-ring; akai-focus rewrites `sel` as knob 5 turns.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
  readonly property string dir: Quickshell.env("XDG_RUNTIME_DIR") + "/akai-ring"

  FileView { id: winFile; path: dir + "/windows.json"; blockLoading: true; watchChanges: true; onFileChanged: reload() }
  FileView { id: selFile; path: dir + "/sel"; blockLoading: true; watchChanges: true; onFileChanged: reload() }

  PanelWindow {
    id: win
    property var wins: JSON.parse(winFile.text() || "[]")
    property int sel: parseInt(selFile.text()) || 0
    readonly property int n: wins.length

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle { anchors.fill: parent; color: "#99000000" }

    Item {
      id: ring
      anchors.centerIn: parent
      readonly property real radius: Math.min(win.width, win.height) * 0.32

      Repeater {
        model: win.wins
        delegate: Rectangle {
          required property var modelData
          required property int index
          readonly property bool active: index === win.sel
          readonly property real angle: (index / win.n) * 2 * Math.PI - Math.PI / 2
          width: 150; height: 150; radius: 24
          x: Math.cos(angle) * ring.radius - width / 2
          y: Math.sin(angle) * ring.radius - height / 2
          scale: active ? 1.25 : 1
          color: active ? "#ee2a2f3a" : "#cc16181d"
          border.width: active ? 4 : 1
          border.color: active ? "#8ab4f8" : "#444a57"
          Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

          Image {
            id: icon
            anchors.centerIn: parent
            width: 80; height: 80
            sourceSize: Qt.size(80, 80)
            source: Quickshell.iconPath(modelData.class.toLowerCase(), true)
          }
          Text {
            visible: icon.status !== Image.Ready
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: modelData.class.replace(/^chrome-/, "").charAt(0).toUpperCase()
            color: "white"; font.pixelSize: 64; font.bold: true
          }
        }
      }

      Text {
        anchors.centerIn: parent
        width: ring.radius * 1.2
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        maximumLineCount: 3
        textFormat: Text.PlainText
        color: "white"; font.pixelSize: 28
        text: win.n ? win.wins[Math.min(win.sel, win.n - 1)].title : ""
      }
    }
  }
}
