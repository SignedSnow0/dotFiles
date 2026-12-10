import QtQuick

// Rounded base-colored module container with Waybar-like click handling.
Item {
  id: root

  property var theme: null
  property int paddingLeft: 10
  property int paddingRight: 10
  property bool shown: true

  default property alias content: contentRow.data

  property real implicitWidthValue: shown ? background.width : 0
  implicitWidth: implicitWidthValue
  implicitHeight: shown ? moduleHeight : 0
  width: implicitWidth
  height: implicitHeight
  visible: shown

  readonly property int moduleHeight: theme ? theme.moduleHeight : 29
  readonly property int moduleRadius: theme ? theme.moduleRadius : 14
  readonly property color moduleColor: theme ? theme.surface : "#141414"
  readonly property color moduleHover: theme ? theme.overlay : "#1e1e1e"
  readonly property color moduleLine: theme ? theme.line : "#2a2a2a"
  readonly property color moduleAccent: theme ? theme.accent : "#8aff9e"

  signal clicked()
  signal middleClicked()
  signal rightClicked()
  signal scrolled(int direction)
  // Positional variants, for modules containing more than one clickable area
  // (the tray icons). Coordinates are relative to the module.
  signal clickedAt(real x, real y, int button)
  signal wheelAt(real x, real y, int angleDelta)

  Rectangle {
    id: background
    width: contentRow.implicitWidth + root.paddingLeft + root.paddingRight
    height: root.moduleHeight
    anchors.verticalCenter: parent.verticalCenter
    radius: root.moduleRadius
    color: mouseArea.containsMouse ? root.moduleHover : root.moduleColor
    border.width: 1
    border.color: mouseArea.containsMouse ? root.moduleAccent : root.moduleLine

    Row {
      id: contentRow
      anchors.centerIn: parent
      spacing: 0
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: background
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor

    onClicked: (event) => {
      if (event.button === Qt.LeftButton)
        root.clicked();
      else if (event.button === Qt.MiddleButton)
        root.middleClicked();
      else if (event.button === Qt.RightButton)
        root.rightClicked();

      root.clickedAt(event.x, event.y, event.button);
    }

    onWheel: (event) => {
      root.scrolled(event.angleDelta.y > 0 ? 1 : -1);
      root.wheelAt(event.x, event.y, event.angleDelta.y);
    }
  }
}
