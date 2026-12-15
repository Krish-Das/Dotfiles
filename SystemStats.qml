import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

RowLayout {
  id: systemStats

  anchors.leftMargin: 8
  anchors.rightMargin: 8
  spacing: 8

  property real cpuUsage: 0
  property int ramPercent: 0
  property int prevIdle: 0
  property int prevTotal: 0

  // CPU delta from /proc/stat
  Process {
    id: cpuProc
    command: ["head", "-n", "1", "/proc/stat"]
    stdout: SplitParser {
      onRead: line => {
        const parts = line.trim().split(/\s+/).slice(1).map(Number)
        const idle = (parts[3] ?? 0) + (parts[4] ?? 0)
        const total = parts.reduce((a, b) => a + b, 0)

        if (systemStats.prevTotal > 0) {
          const dTotal = total - systemStats.prevTotal
          const dIdle = idle - systemStats.prevIdle
          if (dTotal > 0)
            systemStats.cpuUsage = ((dTotal - dIdle) / dTotal) * 100
        }
        systemStats.prevIdle = idle
        systemStats.prevTotal = total
      }
    }
  }

  // RAM percentage from /proc/meminfo
  Process {
    id: ramProc
    command: ["sh", "-c", "awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf \"%d\", (t-a)*100/t}' /proc/meminfo"]
    stdout: SplitParser {
      onRead: line => {
        const val = parseInt(line.trim(), 10)
        if (!isNaN(val))
          systemStats.ramPercent = val
      }
    }
  }

  Timer {
    interval: 3500
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      cpuProc.running = true
      ramProc.running = true
    }
  }

  RowLayout {
    spacing: 4

    Icon {
      text: "neurology"
    }

    Label {
      text: `${Math.round(systemStats.cpuUsage)}%`
      font.family: Theme.monoFont
      color: Theme.content
    }
  }

  RowLayout {
    spacing: 4

    Icon {
      text: "memory_alt"
    }

    Label {
      text: `${systemStats.ramPercent}%`
      font.family: Theme.monoFont
      color: Theme.content
    }
  }
}
