import QtQuick
import Quickshell

BarModule {
  id: root

  paddingLeft: 6
  paddingRight: 6

  onClicked: Quickshell.execDetached(["rofi", "-show", "drun"])

  BarText {
    theme: root.theme
    text: "󰣇"
  }
}
