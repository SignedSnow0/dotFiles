import QtQuick
import Quickshell
import Quickshell.Bluetooth

BarModule {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var connectedDevices: root.adapter
    ? root.adapter.devices.values.filter(device => device.connected)
    : []
  readonly property bool connected: root.connectedDevices.length > 0
  readonly property bool enabled: root.adapter ? root.adapter.enabled : false

  onClicked: Quickshell.execDetached(["rofi-bluetooth"])

  BarText {
    theme: root.theme
    text: root.connected ? "󰂱 " : "󰂲 "
  }
}
