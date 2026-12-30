import QtQuick
import QtQuick.Layouts
import qs.components // qmllint disable unused-imports
import qs.theme

RowLayout {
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

    Ui.Label {
      Layout.fillWidth: true
      color: Theme.content
      font.family: Theme.monoFont
      font.pixelSize: 10
      font.weight: 600
      horizontalAlignment: Text.AlignHCenter
      text: NetSpeed.down.value
    }

    Ui.Label {
      Layout.fillWidth: true
      color: Theme.light5
      font.capitalization: Font.AllUppercase
      font.family: Theme.monoFont
      font.pixelSize: 8
      font.weight: 700
      horizontalAlignment: Text.AlignHCenter
      text: NetSpeed.down.unit
    }
  }
}
