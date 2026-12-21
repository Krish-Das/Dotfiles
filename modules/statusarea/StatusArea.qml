import QtQuick
import QtQuick.Layouts
import "../netspeed"
import qs.components
import qs.theme

Rectangle {
  id: statusarea

  property int padding: 6

  Layout.bottomMargin: 0
  Layout.fillHeight: true
  Layout.topMargin: 4
  color: hover.hovered ? Qt.alpha(Theme.dark2, 0.45) : "transparent"
  implicitWidth: row.implicitWidth + padding * 2
  radius: Theme.radiusSm

  HoverHandler {
    id: hover
  }

  RowLayout {
    id: row

    anchors.centerIn: parent
    spacing: 4

    Ui.Icon {
      id: audio

      Layout.alignment: Qt.AlignVCenter
      fill: true
      text: "volume_up"
    }

    Ui.Icon {
      id: network

      Layout.alignment: Qt.AlignVCenter
      text: "network_wifi_3_bar"
    }

    NetworkSpeed {
    }
  }
}
