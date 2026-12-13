import QtQuick
import Quickshell

Label {
  id: clock

  anchors.centerIn: parent
  color: Theme.content
  font.family: Theme.monoFont
  font.weight: 500
  text: Qt.formatDateTime(clockSource.date, "hh:mm · ddd dd MMM")

  SystemClock {
    id: clockSource
    precision: SystemClock.Minutes
  }
}
