import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "config"
import "modules/activewindows" as ActiveWindows
import "modules/battery" as Battery
import "modules/statusarea" as StatusArea
import "modules/windowcount" as WindowCount
import "modules/workspaces" as Workspaces
import "theme"

PanelWindow {
  id: barWindow

  // false = always visible, windows shrink to make room
  property bool autoHide: Config.bar.autoHide
  readonly property bool hovering: triggerHover.hovered || contentHover.hovered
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

  // State-driven: re-evaluated on any change, so it can't get stuck
  // if a hover transition is missed during the mask/size change.
  onHoveringChanged: if (hovering)
    revealed = true
  onRevealedChanged: if (!revealed && hovering)
    revealed = true

  anchors {
    bottom: true
    left: true
    right: true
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
      id: triggerHover
    }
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

    HoverHandler {
      id: contentHover
    }

    RowLayout {
      spacing: 4

      anchors {
        bottom: parent.bottom
        left: parent.left
        leftMargin: 4
        top: parent.top
      }

      Workspaces.Hyprland {
        screen: barWindow.screen
      }

      WindowCount.WindowCount {
      }

      ActiveWindows.ActiveWindows {
      }
    }

    Clock {
      anchors.centerIn: parent
    }

    RowLayout {
      spacing: 4

      anchors {
        bottom: parent.bottom
        right: parent.right
        rightMargin: 4
        top: parent.top
      }

      StatusArea.StatusArea {
      }

      Battery.BatteryIndicator {
      }
    }
  }

  // Debug logging, enabled via config.json
  Connections {
    function onHoveringChanged() {
      console.log("[bar]", barWindow.screen?.name, "hovering", barWindow.hovering, "trigger", triggerHover.hovered, "content", contentHover.hovered)
    }

    function onRevealedChanged() {
      console.log("[bar]", barWindow.screen?.name, "revealed", barWindow.revealed)
    }

    enabled: Config.debug
    target: barWindow
  }

  // Heartbeat. If this stops while debug logging is enabled, the main thread is blocked.
  Timer {
    interval: 5000
    repeat: true
    running: Config.debug

    onTriggered: console.log("[bar] alive", barWindow.screen?.name, "revealed", barWindow.revealed, "hovering", barWindow.hovering, "timer", hideTimer.running)
  }

  Timer {
    id: hideTimer

    interval: 300
    running: barWindow.revealed && !barWindow.hovering

    onTriggered: barWindow.revealed = false
  }
}
