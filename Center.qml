import QtQuick
import QtQuick.Layouts

Rectangle {
  id: center

  anchors.leftMargin: 4
  implicitWidth: content.implicitWidth + 16
  color: hover.hovered ? Qt.alpha(Theme.content, 0.15) : "transparent"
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
      text: "signal_wifi_4_bar"
    }

    Icon {
      text: "volume_up"
    }
  }
}
