pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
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
  readonly property int fadeWidth: 20
  readonly property real fade: Math.min(0.5, fadeWidth / Math.max(1, list.width))

  Layout.fillHeight: true
  implicitWidth: list.width
  implicitHeight: list.height
  visible: windowsModel.windows.length > 0

  Rectangle {
    id: mask

    x: list.x
    y: list.y
    width: list.width
    height: list.height
    visible: false
    layer.enabled: true
    color: "transparent"

    gradient: Gradient {
      orientation: Gradient.Horizontal

      GradientStop {
        position: 0.0
        color: list.atXBeginning ? "white" : "transparent"

        Behavior on color {
          ColorAnimation {
            duration: 150
          }
        }
      }
      GradientStop {
        position: root.fade
        color: "white"
      }
      GradientStop {
        position: 1.0 - root.fade
        color: "white"
      }
      GradientStop {
        position: 1.0
        color: list.atXEnd ? "white" : "transparent"

        Behavior on color {
          ColorAnimation {
            duration: 150
          }
        }
      }
    }
  }

  WindowsModel {
    id: windowsModel
    screen: root.QsWindow.window?.screen ?? null
    onFocusedChanged: Qt.callLater(root.reveal)
    onWindowsChanged: Qt.callLater(root.reveal)
  }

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
    layer.enabled: contentWidth > width
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: mask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1.0
    }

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
          anchor.item: button
          anchor.edges: Edges.Top
          anchor.gravity: Edges.Top
          anchor.margins.top: -6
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
