import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root

  required property var screen
  readonly property var rows: Hypr.workspaceRows(screen)

  spacing: 0

  // Step to the previous or next shown workspace. Stops at both ends.
  function step(dir) {
    const i = rows.findIndex(r => r.active);
    if (i < 0)
      return;
    const t = Math.max(0, Math.min(rows.length - 1, i + dir));
    if (t !== i)
      Hypr.activateWorkspace(rows[t].id);
  }

  WheelHandler {
    property real acc: 0
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => {
      acc += event.angleDelta.y;
      const steps = Math.trunc(acc / 120);
      if (steps === 0)
        return;
      acc -= steps * 120;
      root.step(-steps);
    }
  }

  Repeater {
    model: root.rows

    delegate: Item {
      id: cell
      required property var modelData

      property real pulse: 1

      implicitWidth: 20
      implicitHeight: label.implicitHeight
      opacity: modelData.urgent ? pulse : 1

      SequentialAnimation {
        running: cell.modelData.urgent
        loops: Animation.Infinite
        NumberAnimation {
          target: cell
          property: "pulse"
          to: 0.4
          duration: 600
        }
        NumberAnimation {
          target: cell
          property: "pulse"
          to: 1
          duration: 600
        }
      }

      Label {
        id: label
        anchors.centerIn: parent
        text: cell.modelData.id
        color: Theme[cell.modelData.tone]
        font.weight: cell.modelData.toneWeight
        font.family: Theme.monoFont
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        onTapped: Hypr.activateWorkspace(cell.modelData.id)
      }
    }
  }
}
