//@ pragma UseQApplication

import QtQuick
import Quickshell
import "components"

ShellRoot {
  Variants {
    model: Quickshell.screens

    Bar {
      required property var modelData

      screen: modelData
      // Waybar runs on the bottom layer; keep the same stacking behavior.
      aboveWindows: false
    }
  }
}
