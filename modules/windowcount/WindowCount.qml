pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
  id: root

  readonly property int regular: total - special
  readonly property int special: windows.filter(w => isSpecial(w.workspace)).length
  readonly property int total: windows.length

  // Windows whose workspace isn't known yet are left out until it is.
  readonly property var windows: Hyprland.toplevels.values.filter(w => w.workspace !== null)

  function isSpecial(workspace) {
    return workspace.type === "special" || workspace.name.startsWith("special:")
  }
}
