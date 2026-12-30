import QtQuick
import QtQuick.Layouts
import qs.components // qmllint disable unused-imports
import qs.theme

RowLayout {
  id: root

  readonly property var rows: Workspaces.workspaceRows(screen)
  required property var screen

  // Step to the previous or next shown workspace. Stops at both ends.
  function step(dir) {
    const i = rows.findIndex(r => r.active)
    if (i < 0)
      return
    const t = Math.max(0, Math.min(rows.length - 1, i + dir))
    if (t !== i)
      Workspaces.activateWorkspace(rows[t].id)
  }

  spacing: 0

  WheelHandler {
    property real acc: 0

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

    onWheel: event => {
      acc += event.angleDelta.y
      const steps = Math.trunc(acc / 120)
      if (steps === 0)
        return
      acc -= steps * 120
      root.step(-steps)
    }
  }

  Repeater {
    model: root.rows

    delegate: Item {
      id: cell

      required property var modelData
      property real pulse: 1

      implicitHeight: label.implicitHeight
      implicitWidth: 20
      opacity: modelData.urgent ? pulse : 1

      SequentialAnimation {
        loops: Animation.Infinite
        running: cell.modelData.urgent

        NumberAnimation {
          duration: 600
          property: "pulse"
          target: cell
          to: 0.4
        }

        NumberAnimation {
          duration: 600
          property: "pulse"
          target: cell
          to: 1
        }
      }

      Ui.Label {
        id: label

        anchors.centerIn: parent
        color: Theme[cell.modelData.tone]
        font.family: Theme.monoFont
        font.weight: cell.modelData.toneWeight
        text: cell.modelData.id
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }

      TapHandler {
        onTapped: Workspaces.activateWorkspace(cell.modelData.id)
      }
    }
  }
}
