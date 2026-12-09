import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "davve.klim-dictate"

  readonly property string cli: Quickshell.env("HOME") + "/.local/bin/klim-dictate"
  property bool enabled: true
  property bool enter: true

  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  function apply(text) {
    try {
      const s = JSON.parse(text)
      root.enabled = s.enabled === true
      root.enter = s.enter === true
    } catch (e) {}
  }

  Process {
    id: probe
    command: [root.cli, "status"]
    stdout: StdioCollector { onStreamFinished: root.apply(text) }
  }

  Process {
    id: toggle
    property string flag: ""
    command: [root.cli, "toggle", flag]
    stdout: StdioCollector { onStreamFinished: root.apply(text) }
  }

  function flip(flag) {
    if (toggle.running) return
    toggle.flag = flag
    toggle.running = true
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!probe.running) probe.running = true
  }

  Row {
    id: row
    anchors.fill: parent

    BarIconButton {
      bar: root.bar
      text: "󰍬"
      dimmed: !root.enabled
      tooltipText: root.enabled ? "KLIM dictation is on (click to turn off)" : "KLIM dictation is off (click to turn on)"
      onPressed: function(b) { if (b === Qt.LeftButton) root.flip("enabled") }
    }

    BarIconButton {
      bar: root.bar
      visible: root.enabled
      text: "󰌑"
      dimmed: !root.enter
      tooltipText: root.enter ? "Auto-Enter after dictation is on (click to turn off)" : "Auto-Enter after dictation is off (click to turn on)"
      onPressed: function(b) { if (b === Qt.LeftButton) root.flip("enter") }
    }
  }
}
