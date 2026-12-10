import QtQuick

// Small hoverable glyph button used by the Spotify dropdown player card.
Rectangle {
  id: root

  property var theme: null
  property string glyph: ""

  signal clicked()

  implicitWidth: controlText.implicitWidth + 20
  implicitHeight: controlText.implicitHeight + 10
  radius: 999
  color: root.enabled && mouseArea.containsMouse
    ? (root.theme ? root.theme.overlay : "#1e1e1e")
    : "transparent"
  opacity: root.enabled ? 1 : 0.4

  Behavior on color {
    ColorAnimation { duration: 100 }
  }

  BarText {
    id: controlText
    anchors.centerIn: parent
    theme: root.theme
    font.pixelSize: 15
    text: root.glyph
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.clicked()
  }
}
