import QtQuick
import QtQuick.Layouts

RowLayout {
  spacing: 2
  visible: Battery.present

  Icon {
    color: Battery.tone
    font.pixelSize: 22
    font.variableAxes: ({
        "FILL": Battery.holding ? 1 : 0
      })
    text: Battery.iconName
  }
  Label {
    color: Battery.tone
    font.weight: 600
    text: Battery.percent + "%"
  }
}
