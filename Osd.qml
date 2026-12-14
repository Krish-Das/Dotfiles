import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick.Layouts

PanelWindow {
  id: root

  readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
  readonly property real volume: audio?.volume ?? 0
  readonly property bool muted: audio?.muted ?? false

  property bool armed: false   // ignore the initial sink binding at startup
  property bool shown: false

  visible: root.shown || card.opacity > 0
  anchors.bottom: true
  margins.bottom: 70
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-osd"
  color: "transparent"
  mask: Region {}
  implicitWidth: 280
  implicitHeight: 80

  PwObjectTracker {
    objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
  }

  Timer {
    running: true
    interval: 1000
    onTriggered: root.armed = true
  }
  Timer {
    id: hideTimer
    interval: 1500
    onTriggered: root.shown = false
  }

  function show() {
    if (!armed)
      return
    shown = true
    hideTimer.restart()
  }

  Connections {
    target: root.audio
    ignoreUnknownSignals: true
    function onVolumeChanged() {
      root.show()
    }
    function onMutedChanged() {
      root.show()
    }
  }

  Rectangle {
    id: card
    anchors.fill: parent
    radius: height / 2
    color: "#2e2e32"
    opacity: root.shown ? 1 : 0
    Behavior on opacity {
      NumberAnimation {
        duration: 150
      }
    }

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 24
      anchors.rightMargin: 24
      spacing: 12

      Icon {
        id: icon
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: 30
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 30
        color: Theme.light1
        text: root.muted || root.volume <= 0 ? "volume_off" : root.volume < 0.34 ? "volume_mute" : root.volume < 0.67 ? "volume_down" : "volume_up"
      }

      Rectangle {
        id: track
        Layout.fillWidth: true
        Layout.preferredHeight: 6
        Layout.alignment: Qt.AlignVCenter
        radius: 3
        color: Qt.alpha(Theme.dark2, 0.8)

        Rectangle {
          width: parent.width * Math.min(root.muted ? 0 : root.volume, 1)
          height: parent.height
          radius: 3
          color: Theme.light1
          Behavior on width {
            NumberAnimation {
              duration: 80
            }
          }
        }
      }

      Label {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: 47
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.volume * 100) + "%"
        color: Theme.light1
        font.pixelSize: 16
        font.bold: true
      }
    }
  }
}
