pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  readonly property alias bar: adapter.bar

  // qmllint disable unresolved-type
  FileView {
    blockLoading: true
    path: Quickshell.shellPath("config.json")
    watchChanges: true

    onFileChanged: reload()

    JsonAdapter {
      id: adapter

      property JsonObject bar: JsonObject {
        property bool autoHide: true
      }
    }
  }
  // qmllint enable unresolved-type
}
