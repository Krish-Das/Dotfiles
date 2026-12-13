import QtQuick
import QtQuick.Layouts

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

    Icon {
      text: "volume_up"
    }
  }

  NetPopup {
    id: netPopup

    anchorItem: network
  }
}
