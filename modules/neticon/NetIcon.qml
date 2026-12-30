import QtQuick
import Quickshell
import qs.components // qmllint disable unused-imports
import qs.theme

Ui.Icon {
  readonly property var colors: ({
      ok: Theme.content,
      dim: Theme.subdued,
      caution: Theme.caution
    })

  color: colors[Net.tone] ?? Theme.content
  text: Net.icon

  TapHandler {
    onTapped: Quickshell.execDetached(["foot", "--window-size-chars=100x35", "--app-id=nmtui", "--title=nmtui", "-e", "nmtui"])
  }
}
