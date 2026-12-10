import QtQuick
import Quickshell
import Quickshell.Networking

BarModule {
  id: root

  readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi)
  readonly property var wiredDevice: Networking.devices.values.find(device => device.type === DeviceType.Wired && device.connected)
  readonly property var wifiNetwork: root.wifiDevice ? root.wifiDevice.networks.values.find(network => network.connected) : null

  readonly property string mode: root.wifiNetwork ? "wifi" : (root.wiredDevice ? "wired" : "disconnected")

  readonly property string label: {
    if (root.mode === "wifi") {
      const essid = root.wifiNetwork.name || "";
      return "󰤨  " + essid;
    }
    if (root.mode === "wired")
      return " ";
    return "󰤮 ";
  }

  onClicked: {
    if (root.wifiDevice)
      Quickshell.execDetached(["rofi", "-show", "wifi", "-iface", root.wifiDevice.name]);
    else
      Quickshell.execDetached(["nm-connection-editor"]);
  }

  BarText {
    theme: root.theme
    text: root.label
  }
}
