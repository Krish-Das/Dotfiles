pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components
import qs.theme

Item {
  id: root

  readonly property int slot: 20
  readonly property int gap: 2
  readonly property int step: slot + gap
  readonly property int maxWidth: 4 * step + slot / 2 // 4.5 icons

  Layout.fillHeight: true
  implicitWidth: list.width
  implicitHeight: list.height
  visible: windowsModel.windows.length > 0

  WindowsModel {
    id: windowsModel
    screen: root.QsWindow.window?.screen ?? null
    onFocusedChanged: Qt.callLater(root.reveal)
    onWindowsChanged: Qt.callLater(root.reveal)
  }

  function reveal() {
    list.forceLayout()
    const index = windowsModel.windows.indexOf(windowsModel.focused)
    if (index >= 0) list.positionViewAtIndex(index, ListView.Contain)
    list.returnToBounds()
  }

  function scrollBy(distance) {
    const end = list.originX + Math.max(0, list.contentWidth - list.width)
    list.contentX = Math.max(list.originX, Math.min(end, list.contentX + distance))
  }

  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => {
      const delta = event.angleDelta.y || event.angleDelta.x
      root.scrollBy(-delta / 120 * root.step)
    }
  }

  ListView {
    id: list

    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(0, Math.min(count * root.step - root.gap, root.maxWidth))
    height: root.slot
    orientation: ListView.Horizontal
    spacing: root.gap
    clip: true
    interactive: false
    boundsBehavior: Flickable.StopAtBounds

    model: ScriptModel {
      values: windowsModel.windows
    }

    delegate: Rectangle {
      id: button

      required property HyprlandToplevel modelData

      width: root.slot
      height: root.slot
      radius: 3
      color: modelData?.activated ? Qt.alpha(Theme.light4, 0.2) : "transparent"

      IconImage {
        id: icon
        anchors.centerIn: parent
        implicitSize: 16
        source: windowsModel.iconFor(button.modelData)
        visible: status === Image.Ready
      }

      Ui.Icon {
        anchors.centerIn: parent
        visible: !icon.visible
        color: Theme.light4
        font.pixelSize: 16
        text: "disabled_visible"
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: windowsModel.focus(button.modelData)
      }

      // A separate popup window, so the thin bar cannot clip it.
      LazyLoader {
        active: mouse.containsMouse

        PopupWindow {
          anchor.item: button
          anchor.edges: Edges.Bottom
          anchor.gravity: Edges.Bottom
          anchor.margins.bottom: -8
          implicitWidth: tip.width + 16
          implicitHeight: tip.height + 8
          color: "transparent"
          visible: true

          Rectangle {
            anchors.fill: parent
            color: Theme.dark4
            border.color: Theme.dark3
            radius: 3

            Ui.Label {
              id: tip
              anchors.centerIn: parent
              width: Math.min(implicitWidth, 360)
              elide: Text.ElideRight
              textFormat: Text.PlainText
              color: Theme.light4
              text: button.modelData?.title || "Untitled"
            }
          }
        }
      }
    }
  }
}
