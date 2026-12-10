import QtQuick
import Quickshell

BarModule {
  id: root

  paddingLeft: 8
  paddingRight: 9

  onClicked: Quickshell.execDetached(["rofi", "-show", "power-menu", "-modi", "power-menu:rofi-power-menu"])

  BarText {
    theme: root.theme
    text: " "
  }
}
