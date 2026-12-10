import QtQuick
import Quickshell
import Quickshell.Services.UPower

BarModule {
  id: root

  readonly property var device: UPower.displayDevice
  // Quickshell exposes the charge level as a fraction, unlike Waybar/UPower.
  readonly property int percent: root.device ? Math.round(root.device.percentage * 100) : 0
  readonly property bool charging: root.device !== null
    && (root.device.state === UPowerDeviceState.Charging
      || root.device.state === UPowerDeviceState.PendingCharge)
  readonly property var icons: ["", "", "", "", ""]

  shown: root.device !== null && root.device !== undefined && root.device.isLaptopBattery

  function batteryIcon() {
    const index = Math.max(0, Math.min(4, Math.round(root.percent / 100 * 4)));
    return root.icons[index];
  }

  BarText {
    theme: root.theme
    // Waybar's format-icons entries carry a trailing space, so the rendered
    // label has two spaces between the icon and the percentage.
    text: root.batteryIcon() + "  " + root.percent + "%" + (root.charging ? "  " : "")
  }
}
