import QtQuick
import Quickshell

// Wi-Fi only, for now: one bar per monitor with the network module at the right.
ShellRoot {
  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData

      color: Theme.surface
      implicitHeight: 28
      screen: modelData

      anchors {
        bottom: true
        left: true
        right: true
      }
      Module {
        id: net

        active: popup.visible
        anchors.right: battery.left
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        iconName: Net.icon
        text: ""
        tone: Net.tone

        onClicked: popup.toggle()
      }
      Workspaces {
        screen: modelData
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
      }
      BatteryIndicator {
        id: battery
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
      }
      NetPopup {
        id: popup

        anchorItem: net
      }
    }
  }
}
