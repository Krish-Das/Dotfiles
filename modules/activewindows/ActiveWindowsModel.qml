//@ pragma Internal
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Logic only: which windows, in what order, with which icon.
Scope {
  id: root

  readonly property var focused: windows.find(w => w.activated) ?? null
  readonly property var monitor: Hyprland.monitors.values.find(m => m.name === screen?.name) ?? null
  readonly property var refreshEvents: ["openwindow", "closewindow", "movewindowv2", "activewindowv2", "changefloatingmode", "fullscreen", "workspacev2", "focusedmonv2", "moveworkspacev2", "togglegroup", "moveintogroup", "moveoutofgroup"]
  property var screen: null

  // Left to right, then top to bottom.
  readonly property var windows: [...(workspace?.toplevels.values ?? [])].sort((a, b) => {
    const p = a.lastIpcObject?.at ?? [Infinity, Infinity]
    const q = b.lastIpcObject?.at ?? [Infinity, Infinity]
    return (p[0] - q[0]) || (p[1] - q[1]) || String(a.address).localeCompare(String(b.address))
  })
  // Special workspaces are separate from activeWorkspace, so they never show up here.
  readonly property var workspace: monitor?.activeWorkspace ?? null

  function focus(window) {
    window?.wayland?.activate()
  }

  // Returns "" when nothing matches; the view then shows the fallback glyph.
  function iconFor(window) {
    if (!window)
      return ""
    // Re-evaluate once desktop entries load.
    DesktopEntries.applications.values
    const id = window.wayland?.appId || window.lastIpcObject?.class || ""
    if (!id)
      return ""

    const entry = DesktopEntries.heuristicLookup(id)
    for (const name of [entry?.icon, id, id.toLowerCase()]) {
      if (!name)
        continue
      if (name.startsWith("/"))
        return "file://" + name
      const path = Quickshell.iconPath(name, true)
      if (path)
        return path
    }
    return ""
  }

  Component.onCompleted: Hyprland.refreshToplevels()

  Connections {
    function onRawEvent(event) {
      if (root.refreshEvents.includes(event.name))
        debounce.restart()
    }

    target: Hyprland
  }

  // One-shot, not polling: merges a burst of events into a single refresh.
  Timer {
    id: debounce

    interval: 50

    onTriggered: Hyprland.refreshToplevels()
  }
}
