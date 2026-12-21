pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  readonly property var down: format(rxRate)
  property var ignore: /^(lo|docker|veth|br-)/
  property int interval: 3 * 1000
  property var last: null
  property real rxRate: 0
  property real txRate: 0
  readonly property var up: format(txRate)

  function format(bytes) {
    let v = bytes / 1024
    let unit = "KB/s"
    let digits = v < 100 ? 1 : 0
    if (Math.round(v) >= 1000) {
      v /= 1024
      unit = "MB/s"
      digits = v < 10 ? 2 : v < 100 ? 1 : 0
    }
    return {
      value: v.toFixed(digits),
      unit: unit
    }
  }

  function update(raw) {
    let rx = 0, tx = 0
    for (const line of raw.split("\n").slice(2)) {
      const [name, rest] = line.split(":")
      if (!rest || root.ignore.test(name.trim()))
        continue
      const f = rest.trim().split(/\s+/)
      rx += Number(f[0])
      tx += Number(f[8])
    }
    const now = Date.now()
    if (last) {
      const dt = (now - last.t) / 1000
      rxRate = Math.max(0, (rx - last.rx) / dt)
      txRate = Math.max(0, (tx - last.tx) / dt)
    }
    last = {
      rx,
      tx,
      t: now
    }
  }

  FileView {
    id: file

    path: "/proc/net/dev"

    onLoaded: root.update(text())
  }

  Timer {
    interval: root.interval
    repeat: true
    running: true
    triggeredOnStart: true

    onTriggered: file.reload()
  }
}
