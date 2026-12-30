import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.components // qmllint disable unused-imports
import qs.theme

Pane {
  Layout.fillHeight: true
  horizontalPadding: 6
  verticalPadding: 0

  background: Item {
    Rectangle {
      anchors.fill: parent
      anchors.margins: 3
      color: Qt.alpha(Theme.dark4, 0.65)
      radius: Theme.radiusSm
    }
  }
  contentItem: RowLayout {
    spacing: 3

    Ui.Icon {
      Layout.topMargin: 1
      color: Theme.dark1
      font.pixelSize: 17
      text: "tab_group"
    }

    Ui.Label {
      color: Theme.light3
      font.family: Theme.monoFont
      font.weight: Font.Bold
      text: WindowCountService.regular
    }

    Ui.Label {
      Layout.leftMargin: -3
      color: Theme.dark1
      font.family: Theme.monoFont
      text: WindowCountService.special > 0 ? `+${WindowCountService.special}` : ""
      visible: WindowCountService.special > 0
    }
  }
}
