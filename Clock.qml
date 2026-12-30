import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components // qmllint disable unused-imports
import qs.theme

RowLayout {
  id: clock

  layoutDirection: Qt.RightToLeft

  Ui.Label {
    Layout.alignment: Qt.AlignVCenter
    color: Theme.content
    font.weight: 700
    text: Qt.formatDateTime(clockSource.date, "hh:mm")
  }

  Ui.Label {
    Layout.alignment: Qt.AlignVCenter
    color: Theme.content
    font.family: Theme.monoFont
    text: "·"
  }

  Ui.Label {
    Layout.alignment: Qt.AlignVCenter
    color: Theme.content
    font.capitalization: Font.AllUppercase
    font.family: Theme.monoFont
    font.weight: 500
    text: Qt.formatDateTime(clockSource.date, "ddd dd MMM")
  }

  SystemClock {
    id: clockSource

    precision: SystemClock.Minutes
  }
}
