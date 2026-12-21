import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "config"
import "modules/battery" as Battery
import "modules/workspaces" as Workspaces
import "theme"

PanelWindow {
  id: barWindow

  // false = always visible, windows shrink to make room
  property bool autoHide: Config.bar.autoHide
  required property var modelData
  property bool revealed: false
  readonly property bool shown: !autoHide || revealed

  WlrLayershell.layer: WlrLayer.Top
  color: "transparent"

  // auto-hide floats over windows, pinned reserves the bar's height
  exclusionMode: autoHide ? ExclusionMode.Ignore : ExclusionMode.Auto
  implicitHeight: Config.bar.height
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
      spacing: 0

      anchors {
        bottom: parent.bottom
        left: parent.left
        leftMargin: 4
        rightMargin: 4
        top: parent.top
      }

      Workspaces.Hyprland {
        screen: barWindow.screen
      }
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

      Battery.BatteryIndicator {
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
          barWindow.revealed = true
        } else {
          hideTimer.restart()
        }
      }
    }
  }

  Timer {
    id: hideTimer

    interval: 300

    onTriggered: barWindow.revealed = false
  }
}
