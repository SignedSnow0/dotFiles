import QtQuick
import Quickshell

// One top bar per screen.
PanelWindow {
  id: bar

  anchors {
    top: true
    left: true
    right: true
  }

  implicitHeight: theme.barHeight
  exclusiveZone: theme.barHeight
  color: "transparent"
  focusable: false

  Theme {
    id: theme
  }

  Item {
    anchors.fill: parent

    Row {
      id: leftGroup

      anchors {
        left: parent.left
        leftMargin: theme.barMargin
        verticalCenter: parent.verticalCenter
      }

      spacing: theme.leftGroupSpacing

      Launcher { theme: theme }
      SleepToggle { theme: theme }
      Spotify { theme: theme }
    }

    Clock {
      theme: theme
      anchors.centerIn: parent
    }

    Row {
      id: rightGroup

      anchors {
        right: parent.right
        rightMargin: theme.barMargin
        verticalCenter: parent.verticalCenter
      }

      spacing: theme.moduleSpacing

      WireGuard { theme: theme }
      Audio { theme: theme }
      Network { theme: theme }
      Bluetooth { theme: theme }
      Battery { theme: theme }
      Updates { theme: theme }
      Power { theme: theme }
    }
  }
}
