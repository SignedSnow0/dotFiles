import QtQuick
import Quickshell
import Quickshell.Io

BarModule {
  id: root

  property bool sleepingEnabled: true
  property string statusText: "󰒲"

  paddingRight: 14

  onClicked: if (!toggleProcess.running) toggleProcess.running = true

  BarText {
    theme: root.theme
    text: root.statusText
  }

  Process {
    id: checkProcess
    command: ["bash", Quickshell.shellPath("scripts/toggle_sleep.sh"), "check"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const status = JSON.parse(this.text);
          root.sleepingEnabled = status.class === "on";
          root.statusText = status.text || (root.sleepingEnabled ? "󰒲" : "󰒳");
        } catch (error) {
          console.warn("sleep: could not parse status:", error);
        }
      }
    }
  }

  Process {
    id: toggleProcess
    command: ["bash", Quickshell.shellPath("scripts/toggle_sleep.sh")]
    onExited: if (!checkProcess.running) checkProcess.running = true
  }

  Timer {
    interval: 5000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: if (!checkProcess.running) checkProcess.running = true
  }
}
