pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."

// All open windows, one row per workspace.
// Toggle with: qs ipc call windows toggle
Scope {
  id: root

  property int col: 0
  property int row: 0
  // [{ id, name, monitor, windows }], special workspaces last
  readonly property var rows: {
    const groups = {}
    for (const t of Hyprland.toplevels.values) {
      const ws = t.workspace
      if (!ws)
        continue
      if (!groups[ws.id])
        groups[ws.id] = {
          id: ws.id,
          name: ws.name,
          monitor: ws.monitor?.name ?? "",
          windows: []
        }
      groups[ws.id].windows.push(t)
    }
    const rank = g => g.id < 0 ? 100000 - g.id : g.id
    return Object.values(groups).sort((a, b) => rank(a) - rank(b))
  }
  property bool shown: false
  property var targetScreen: null

  function activate() {
    shown = false
    focusSelected()
  }

  // Focus the compositor to the currently selected window without closing the overview
  function focusSelected() {
    rows[row]?.windows[col]?.wayland?.activate()
  }

  function move(dr, dc) {
    if (!rows.length)
      return
    if (dr) {
      row = (row + dr + rows.length) % rows.length
      col = Math.min(col, rows[row].windows.length - 1)
    } else {
      const n = rows[row].windows.length
      col = (col + dc + n) % n
    }
  }

  function open() {
    Hyprland.refreshToplevels()
    targetScreen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? null
    // Start on the focused window
    row = 0
    col = 0
    rows.forEach((g, r) => g.windows.forEach((t, c) => {
        if (t === Hyprland.activeToplevel) {
          row = r
          col = c
        }
      }))
    shown = true
  }

  // Keep the selection valid when windows close
  onRowsChanged: {
    row = Math.max(0, Math.min(row, rows.length - 1))
    col = Math.max(0, Math.min(col, (rows[row]?.windows.length ?? 1) - 1))
  }

  IpcHandler {
    function toggle(): void {
      if (root.shown)
        root.shown = false
      else
        root.open()
    }

    target: "windows"
  }

  // Nothing exists (or captures) while closed
  LazyLoader {
    active: root.shown

    PanelWindow {
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "windows-overview"
      color: Qt.alpha(Theme.dark5, 0.85)
      exclusionMode: ExclusionMode.Ignore
      screen: root.targetScreen

      anchors {
        bottom: true
        left: true
        right: true
        top: true
      }

      MouseArea {
        anchors.fill: parent

        onClicked: root.shown = false
      }

      Item {
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
          const k = event.key
          if (k === Qt.Key_Escape || k === Qt.Key_Q)
            root.shown = false
          else if (k === Qt.Key_Return || k === Qt.Key_Enter)
            root.activate()
          else if (k === Qt.Key_H || k === Qt.Key_Left)
            root.move(0, -1)
          else if (k === Qt.Key_L || k === Qt.Key_Right)
            root.move(0, 1)
          else if (k === Qt.Key_K || k === Qt.Key_Up)
            root.move(-1, 0)
          else if (k === Qt.Key_J || k === Qt.Key_Down)
            root.move(1, 0)
          else
            return
          event.accepted = true
        }
      }

      Label {
        anchors.centerIn: parent
        color: Theme.subdued
        font.pixelSize: 18
        text: "No open windows"
        visible: root.rows.length === 0
      }

      Flickable {
        id: flick

        anchors.fill: parent
        anchors.margins: 48
        clip: true
        contentHeight: list.height

        Column {
          id: list

          spacing: 28
          width: flick.width

          Repeater {
            model: root.rows

            Column {
              id: group

              readonly property bool current: root.row === index
              required property int index
              required property var modelData
              // Tiles shrink so a whole workspace fits on one line
              readonly property real tileWidth: Math.min(300, (width - 12 * (modelData.windows.length - 1)) / modelData.windows.length)

              function reveal() {
                if (!current)
                  return
                if (y < flick.contentY)
                  flick.contentY = y
                else if (y + height > flick.contentY + flick.height)
                  flick.contentY = y + height - flick.height
              }

              spacing: 8
              width: list.width

              Component.onCompleted: Qt.callLater(reveal)
              onCurrentChanged: reveal()

              Label {
                color: group.current ? Theme.blue1 : Theme.subdued
                font.pixelSize: 15
                font.weight: 600
                text: (group.modelData.id < 0 ? group.modelData.name.replace("special:", "") : "Workspace " + group.modelData.name) + (Quickshell.screens.length > 1 ? " on " + group.modelData.monitor : "")
              }

              Row {
                spacing: 12

                Repeater {
                  model: group.modelData.windows

                  Column {
                    id: tile

                    required property int index
                    required property var modelData
                    readonly property bool selected: group.current && root.col === index

                    spacing: 6
                    width: group.tileWidth

                    Rectangle {
                      border.color: tile.selected ? Theme.blue1 : "transparent"
                      border.width: 2
                      color: Qt.alpha("black", 0.25)
                      height: width * 0.6
                      radius: Theme.radiusM5
                      width: tile.width

                      ScreencopyView {
                        id: preview

                        anchors.centerIn: parent
                        captureSource: tile.modelData.wayland
                        constraintSize: Qt.size(parent.width - 8, parent.height - 8)
                        live: true
                      }

                      // Fallback until a frame arrives
                      Label {
                        anchors.centerIn: parent
                        color: Theme.subdued
                        horizontalAlignment: Text.AlignHCenter
                        text: tile.modelData.wayland?.appId ?? ""
                        visible: !preview.hasContent
                        width: parent.width - 16
                      }

                      MouseArea {
                        anchors.fill: parent

                        onClicked: {
                          root.row = group.index
                          root.col = tile.index
                          root.activate()
                        }
                      }
                    }

                    Label {
                      color: tile.selected ? Theme.content : Theme.light5
                      font.pixelSize: 13
                      text: tile.modelData.title
                      width: tile.width
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
