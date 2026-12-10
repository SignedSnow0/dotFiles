import QtQuick
import Quickshell
import Quickshell.Io

BarModule {
  id: root

  property bool connected: false
  property string interfaceName: ""

  onClicked: if (!toggleProcess.running) toggleProcess.running = true

  Row {
    BarText {
      theme: root.theme
      text: root.connected ? "󰒘 " : "󰦞 "
    }

    BarText {
      theme: root.theme
      text: root.interfaceName
      visible: root.interfaceName !== ""
    }
  }

  Process {
    id: statusProcess
    command: ["bash", Quickshell.shellPath("scripts/wireguard_manager.sh"), "-s"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const status = JSON.parse(this.text);
          root.connected = status.alt === "connected";
          root.interfaceName = status.text || "";
        } catch (error) {
          console.warn("wireguard: could not parse status:", error);
        }
      }
    }
  }

  Process {
    id: toggleProcess
    command: ["bash", Quickshell.shellPath("scripts/wireguard_manager.sh"), "-t"]
    stdout: StdioCollector {}
    onExited: if (!statusProcess.running) statusProcess.running = true
  }

  Timer {
    interval: 10000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: if (!statusProcess.running) statusProcess.running = true
  }
}
