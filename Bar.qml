import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "theme"

PanelWindow {
  id: barWindow

  required property var modelData
  property bool shown: false

  WlrLayershell.layer: WlrLayer.Top
  color: "transparent"

  // float over windows; fullscreen windows cover the Top layer
  exclusionMode: ExclusionMode.Ignore
  implicitHeight: 32
  screen: modelData

  // only this area takes mouse input, the rest clicks through
  mask: Region {
    item: trigger
  }

  anchors {
    bottom: true
    left: true
    right: true
  }

  Rectangle {
    color: Theme.dark5
    height: parent.height
    width: parent.width
    y: barWindow.shown ? 0 : height

    Behavior on y {
      NumberAnimation {
        duration: 180
        easing.type: Easing.OutCubic
      }
    }

    RowLayout {
      anchors.bottom: parent.bottom
      anchors.left: parent.left
      anchors.top: parent.top
      spacing: 4
      width: parent.height
    }

    Clock {
      anchors.centerIn: parent
    }

    RowLayout {
      spacing: 0

      anchors {
        bottom: parent.bottom
        leftMargin: 4
        right: parent.right
        rightMargin: 4
        top: parent.top
      }
    }
  }

  Item {
    id: trigger

    // 2px strip while hidden, whole bar while shown
    height: barWindow.shown ? barWindow.height : 2

    anchors {
      bottom: parent.bottom
      left: parent.left
      right: parent.right
    }

    HoverHandler {
      onHoveredChanged: {
        if (hovered) {
          hideTimer.stop()
          barWindow.shown = true
        } else {
          hideTimer.restart()
        }
      }
    }
  }

  Timer {
    id: hideTimer

    interval: 300

    onTriggered: barWindow.shown = false
  }
}
