import QtQuick
import Quickshell
import Quickshell.Io

BarModule {
  id: root

  property int updateCount: -1
  readonly property bool hasUpdates: root.updateCount > 0

  onClicked: if (!countProcess.running) countProcess.running = true

  BarText {
    theme: root.theme
    color: root.hasUpdates
      ? (root.theme ? root.theme.accent : "#8aff9e")
      : (root.theme ? root.theme.subtle : "#8c8c8c")
    text: root.updateCount < 0 ? "󰚰 …" : "󰚰 " + root.updateCount
  }

  Process {
    id: countProcess
    command: ["bash", Quickshell.shellPath("scripts/update_count.sh")]
    stdout: StdioCollector {
      onStreamFinished: {
        const count = parseInt(this.text.trim(), 10);
        root.updateCount = isNaN(count) ? 0 : count;
      }
    }
  }

  Timer {
    interval: 5 * 60 * 1000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: if (!countProcess.running) countProcess.running = true
  }
}
