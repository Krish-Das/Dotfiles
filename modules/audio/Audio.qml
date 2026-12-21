pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.theme

// Default sink state: enough for the bar icon and mute toggle.
Singleton {
  readonly property string icon: muted ? "volume_off" : "volume_up"
  readonly property bool muted: !!sink && !!sink.audio && sink.audio.muted
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property color tone: muted ? Theme.red1 : Theme.content

  function toggleMute() {
    if (sink && sink.audio)
      sink.audio.muted = !sink.audio.muted
  }

  // PipeWire nodes are unbound until tracked; without this, mute writes fail.
  PwObjectTracker {
    objects: sink ? [sink] : []
  }
}
