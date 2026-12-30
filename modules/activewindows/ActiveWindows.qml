pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components // qmllint disable unused-imports
import qs.theme

Item {
  id: root

  readonly property real fade: Math.min(0.5, fadeWidth / Math.max(1, list.width))
  readonly property int fadeWidth: 20
  readonly property int gap: 2
  readonly property int maxWidth: 4 * step + slot / 2 // 4.5 icons
  readonly property int slot: 20
  readonly property int step: slot + gap

  function reveal() {
    list.forceLayout()
    const index = windowsModel.windows.indexOf(windowsModel.focused)
    if (index >= 0) {
      list.positionViewAtIndex(index, ListView.Contain)
      if (list.contentWidth > list.width) {
        const itemLeft = index * root.step
        const itemRight = itemLeft + root.slot
        const maxX = list.originX + list.contentWidth - list.width
        let x = list.contentX
        if (x > list.originX && itemLeft - x < root.fadeWidth)
          x = itemLeft - root.fadeWidth
        if (x < maxX && itemRight - x > list.width - root.fadeWidth)
          x = itemRight - list.width + root.fadeWidth
        list.contentX = Math.max(list.originX, Math.min(maxX, x))
      }
    }
    list.returnToBounds()
  }

  function scrollBy(distance) {
    const end = list.originX + Math.max(0, list.contentWidth - list.width)
    list.contentX = Math.max(list.originX, Math.min(end, list.contentX + distance))
  }

  Layout.fillHeight: true
  implicitHeight: list.height
  implicitWidth: list.width
  visible: windowsModel.windows.length > 0

  Rectangle {
    id: mask

    color: "transparent"
    height: list.height
    layer.enabled: true
    visible: false
    width: list.width
    x: list.x
    y: list.y

    gradient: Gradient {
      orientation: Gradient.Horizontal

      GradientStop {
        color: list.atXBeginning ? "white" : "transparent"
        position: 0.0

        Behavior on color {
          ColorAnimation {
            duration: 150
          }
        }
      }

      GradientStop {
        color: "white"
        position: root.fade
      }

      GradientStop {
        color: "white"
        position: 1.0 - root.fade
      }

      GradientStop {
        color: list.atXEnd ? "white" : "transparent"
        position: 1.0

        Behavior on color {
          ColorAnimation {
            duration: 150
          }
        }
      }
    }
  }

  ActiveWindowsModel {
    id: windowsModel

    screen: root.QsWindow.window?.screen ?? null

    onFocusedChanged: Qt.callLater(root.reveal)
    onWindowsChanged: Qt.callLater(root.reveal)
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
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    height: root.slot
    interactive: false
    layer.enabled: contentWidth > width
    orientation: ListView.Horizontal
    spacing: root.gap
    width: Math.max(0, Math.min(count * root.step - root.gap, root.maxWidth))

    delegate: Rectangle {
      id: button

      required property HyprlandToplevel modelData

      color: modelData?.activated ? Qt.alpha(Theme.light4, 0.2) : "transparent"
      height: root.slot
      radius: 3
      width: root.slot

      IconImage {
        id: icon

        anchors.centerIn: parent
        implicitSize: 16
        source: windowsModel.iconFor(button.modelData)
        visible: status === Image.Ready
      }

      Ui.Icon {
        anchors.centerIn: parent
        color: Theme.light4
        font.pixelSize: 16
        text: "disabled_visible"
        visible: !icon.visible
      }

      HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
      }

      TapHandler {
        onTapped: windowsModel.focus(button.modelData)
      }

      // A separate popup window, so the thin bar cannot clip it.
      LazyLoader {
        active: hover.hovered

        PopupWindow {
          anchor.edges: Edges.Top
          anchor.gravity: Edges.Top
          anchor.item: button
          anchor.margins.top: -6
          color: "transparent"
          implicitHeight: tip.height + 8
          implicitWidth: tip.width + 16
          visible: true

          Rectangle {
            anchors.fill: parent
            border.color: Theme.dark3
            color: Theme.dark4
            radius: 3

            Ui.Label {
              id: tip

              anchors.centerIn: parent
              color: Theme.light4
              elide: Text.ElideRight
              text: button.modelData?.title || "Untitled"
              textFormat: Text.PlainText
              width: Math.min(implicitWidth, 360)
            }
          }
        }
      }
    }
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: mask
      maskSpreadAtMin: 1.0
      maskThresholdMin: 0.5
    }
    model: ScriptModel {
      values: windowsModel.windows
    }
  }
}
