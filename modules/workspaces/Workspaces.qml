pragma Singleton
import Quickshell
import Quickshell.Hyprland
import "WorkspaceModel.js" as Model

Singleton {
  readonly property int maxWorkspace: 10

  function workspaceRows(screen) {
    const monitor = Hyprland.monitorFor(screen);
    return Model.workspaceRows(Hyprland.workspaces.values, monitor ? monitor.name : "", maxWorkspace);
  }

  // activate() is the module's own switch, so it works in Lua mode too.
  function activateWorkspace(id) {
    const list = Hyprland.workspaces.values;
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        list[i].activate();
        return;
      }
    }
  }
}
