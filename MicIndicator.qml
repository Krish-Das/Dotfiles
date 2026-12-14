import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire

// Orange dot pinned to the screen's top right while any app is capturing a mic.
PanelWindow {
  id: root

  property color dotColor: "#ff9f0a"
  property var ignore: ["pavucontrol", "PulseAudio Volume Control"]

  readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream && !n.isSink)
  readonly property var live: streams.filter(n => !ignore.includes(n.properties["application.name"] ?? ""))
  readonly property bool active: live.length > 0
  readonly property string apps: live.map(n => n.properties["application.name"] ?? n.name).join(", ")

  PwObjectTracker {
    objects: root.streams
  }

  anchors {
    top: true
    left: true
  }
  margins {
    top: 8
    left: 8
  }
  implicitWidth: 6
  implicitHeight: 6
  color: "transparent"
  visible: active

  exclusionMode: ExclusionMode.Ignore     // don't reserve space like a bar
  WlrLayershell.layer: WlrLayer.Overlay   // sit above windows
  WlrLayershell.namespace: "mic-indicator"
  mask: Region {}                         // empty input region: clicks pass through

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: root.dotColor
  }
}
