import Quickshell
import Quickshell.Io

// Run with:  qs -p /path/to/this/dir
// Toggle with: qs -p /path/to/this/dir ipc call clipboard toggle
ShellRoot {
  Store { id: clipboardStore }

  Launcher {
    id: launcher
    store: clipboardStore
  }

  IpcHandler {
    target: "clipboard"
    function toggle(): void { launcher.toggleLauncher() }
  }
}
