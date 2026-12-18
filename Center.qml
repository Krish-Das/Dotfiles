import QtQuick
import QtQuick.Layouts
import "sandbox" as Sandbox

Rectangle {
  id: center

  anchors.leftMargin: 4
  color: hover.hovered || netPopup.visible ? Qt.alpha(Theme.dark2, 0.45) : "transparent"
  implicitWidth: content.implicitWidth + 16
  radius: Theme.radiusSm

  HoverHandler {
    id: hover
  }

  RowLayout {
    id: content

    anchors.fill: parent
    anchors.leftMargin: 8
    anchors.rightMargin: 8
    spacing: 8

    Icon {
      id: network

      Layout.alignment: Qt.AlignVCenter
      color: Net.tone
      name: Net.icon

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: netPopup.toggle()
      }
    }

    RowLayout {
      Layout.leftMargin: -4
      spacing: 0
      visible: true

      anchors {
        leftMargin: 8
        rightMargin: 8
      }

      ColumnLayout {
        readonly property int preferredWidth: 26

        Layout.minimumWidth: preferredWidth
        Layout.preferredWidth: preferredWidth
        spacing: -2

        Label {
          Layout.fillWidth: true
          color: Theme.content
          font.family: Theme.monoFont
          font.pixelSize: 10
          font.weight: 600
          horizontalAlignment: Text.AlignHCenter
          text: Sandbox.NetSpeed.down.value
        }

        Label {
          Layout.fillWidth: true
          color: Theme.light5
          font.capitalization: Font.AllUppercase
          font.family: Theme.monoFont
          font.pixelSize: 8
          font.weight: 700
          horizontalAlignment: Text.AlignHCenter
          text: Sandbox.NetSpeed.down.unit
        }
      }
    }

    Icon {
      id: audio

      Layout.alignment: Qt.AlignVCenter
      color: Audio.tone
      name: Audio.icon

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: Audio.toggleMute()
      }
    }
  }

  NetPopup {
    id: netPopup

    anchorItem: network
  }
}
