import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "davve.voice-language"

  property string language: ""

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  FileView {
    path: Quickshell.env("HOME") + "/.config/superwhisper/preferences.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        root.language = String(JSON.parse(text()).language || "auto").slice(0, 5).toUpperCase()
      } catch (e) {} // a read during a write; the next change event reads the file again
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰗋"
    labelText: root.language
    tooltipText: root.language === "SV" ? "Voice: Swedish (click for English)"
      : root.language === "EN" ? "Voice: English (click for Swedish)"
      : "Voice: " + root.language + " (click for Swedish)"
    onPressed: function(b) {
      if (b === Qt.LeftButton) Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/superwhisper-language-next"])
    }
  }
}
