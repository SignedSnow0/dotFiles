import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

BarModule {
  id: root

  property int iconSize: theme ? theme.iconSize : 13
  property int iconSpacing: 8
  property var activeMenu: null

  paddingLeft: 8
  paddingRight: 8
  shown: SystemTray.items.values.length > 0

  // BarModule owns the full-width mouse area, so clicks and scrolls are
  // resolved to an individual icon here instead of in the delegates.
  function itemAt(x, y) {
    const origin = trayRow.mapToItem(root, 0, 0);
    const local = x - origin.x;
    if (local < 0 || y < 0 || y > root.height)
      return null;

    const step = root.iconSize + root.iconSpacing;
    const index = Math.floor(local / step);
    if (local - index * step > root.iconSize)
      return null;

    const items = SystemTray.items.values;
    return index >= 0 && index < items.length ? items[index] : null;
  }

  function openMenu(item) {
    if (!item)
      return;
    if (item.hasMenu && item.menu) {
      root.activeMenu = item.menu;
      menuAnchor.open();
    } else {
      item.activate();
    }
  }

  onClickedAt: (x, y, button) => {
    const item = root.itemAt(x, y);
    if (!item)
      return;

    if (button === Qt.RightButton)
      root.openMenu(item);
    else if (button === Qt.MiddleButton)
      item.secondaryActivate();
    else if (item.onlyMenu && item.hasMenu)
      root.openMenu(item);
    else
      item.activate();
  }

  onWheelAt: (x, y, angleDelta) => {
    const item = root.itemAt(x, y);
    if (item)
      item.scroll(angleDelta > 0 ? 1 : -1, false);
  }

  Row {
    id: trayRow
    spacing: root.iconSpacing

    Repeater {
      model: SystemTray.items

      delegate: Item {
        id: trayIcon

        required property var modelData

        width: root.iconSize
        height: root.iconSize

        Image {
          anchors.fill: parent
          source: trayIcon.modelData.icon
          sourceSize.width: root.iconSize
          sourceSize.height: root.iconSize
          fillMode: Image.PreserveAspectFit
          smooth: true
        }
      }
    }
  }

  // Tray menus are native platform menus. Quickshell needs QApplication mode
  // for these; shell.qml sets the matching pragma.
  QsMenuAnchor {
    id: menuAnchor
    menu: root.activeMenu
    anchor.item: root
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.adjustment: PopupAdjustment.Slide
  }
}
