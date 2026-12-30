import QtQuick
import Quickshell
import qs.components // qmllint disable unused-imports

Ui.Icon {
  id: audio

  color: Audio.tone
  text: Audio.icon

  TapHandler {
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton

    onTapped: (eventPoint, button) => {
      if (button === Qt.MiddleButton)
        Audio.toggleMute()
      else
        Quickshell.execDetached(["foot", "--window-size-chars=100x35", "--app-id=wiremix", "--title=wiremix", "-e", "wiremix"])
    }
  }
}
