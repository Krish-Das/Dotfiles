import QtQuick
import QtQuick.Layouts
import qs.components

RowLayout {
  spacing: 2
  visible: Battery.present

  Ui.Icon {
    color: Battery.tone
    font.pixelSize: 22
    font.variableAxes: ({
        "FILL": Battery.holding ? 1 : 0
      })
    text: Battery.iconName
  }

  Ui.Label {
    color: Battery.tone
    font.weight: 600
    text: Battery.percent + "%"
  }
}
