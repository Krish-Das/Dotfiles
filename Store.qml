import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history: captures copies with `wl-paste --watch`, keeps the
// newest 500 in a JSON file, and puts an entry back on the clipboard.
Scope {
  id: store

  readonly property int maxEntries: 500
  readonly property string dir: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/qs-clipboard"
  // Newest first. Each: { id, type: "text"|"image", text, mime, path, bytes, time }
  // `path` is set for images and for long text (where `text` is only a preview).
  property var entries: []

  function add(o) {
    if (!o || !o.hash)
      return
    let existing = null
    const list = []
    for (let i = 0; i < store.entries.length; i++) {
      const e = store.entries[i]
      if (e.id === o.hash)
        existing = e
      else
        list.push(e)
    }
    if (existing && existing.pinned) {
      // Keep pinned entry in place and keep its pin; refresh content/time.
      const kept = store.entries.map(function (e) {
        if (e.id !== o.hash)
          return e

        return {
          id: o.hash,
          type: o.type,
          text: o.text || "",
          mime: o.mime || "",
          path: o.path || "",
          bytes: o.bytes || 0,
          time: Date.now(),
          pinned: true
        }
      })
      store.entries = kept
      store.save()
      return
    }
    list.unshift({
      id: o.hash,
      type: o.type,
      text: o.text || "",
      mime: o.mime || "",
      path: o.path || "",
      bytes: o.bytes || 0,
      time: Date.now(),
      pinned: false
    })
    // Keep all pinned entries; trim oldest non-pinned beyond the cap.
    let overflow = list.length - store.maxEntries
    if (overflow > 0) {
      const trimmed = []
      for (let i = list.length - 1; i >= 0 && overflow > 0; i--) {
        if (!list[i].pinned) {
          trimmed.push(list[i])
          list.splice(i, 1)
          overflow--
        }
      }
      store.deleteFiles(trimmed)
    }
    store.entries = list
    store.save()
  }

  // Delete the stored image / long-text files that belong to these entries.
  function deleteFiles(list) {
    const files = list.map(function (e) {
      return e.path
    }).filter(function (p) {
      return p
    })
    if (files.length)
      Quickshell.execDetached(["rm", "-f", "--"].concat(files))
  }

  function remove(id) {
    const removed = []
    const kept = []
    for (let i = 0; i < store.entries.length; i++) {
      const e = store.entries[i]
      if (e.id === id)
        removed.push(e)
      else
        kept.push(e)
    }
    if (removed.length === 0)
      return
    store.deleteFiles(removed)
    store.entries = kept
    store.save()
  }

  function clear() {
    const removed = []
    const kept = []
    for (let i = 0; i < store.entries.length; i++) {
      const e = store.entries[i]
      if (e.pinned)
        kept.push(e)
      else
        removed.push(e)
    }
    if (removed.length === 0)
      return
    store.deleteFiles(removed)
    store.entries = kept
    store.save()
  }

  function togglePin(id) {
    let changed = false
    const list = store.entries.map(function (e) {
      if (e.id !== id)
        return e

      changed = true
      return {
        id: e.id,
        type: e.type,
        text: e.text || "",
        mime: e.mime || "",
        path: e.path || "",
        bytes: e.bytes || 0,
        time: e.time || 0,
        pinned: !e.pinned
      }
    })
    if (!changed)
      return
    store.entries = list
    store.save()
  }

  function save() {
    file.setText(JSON.stringify({
      v: 1,
      entries: store.entries
    }))
  }

  function copy(e) {
    if (!e)
      return
    if (cp.running)
      cp.running = false

    cp.pendingText = ""
    cp.stdinEnabled = false
    if (e.path) {
      // Contents never go through argv: wl-copy reads the file on stdin.
      cp.command = ["sh", "-c", 'exec wl-copy ${1:+--type "$1"} <"$2"', "qs-clipboard", e.type === "image" ? e.mime : "", e.path]
    } else {
      cp.command = ["wl-copy"]
      cp.pendingText = e.text
      cp.stdinEnabled = true
    }
    cp.running = true
  }

  Process {
    id: cp

    property string pendingText: ""

    onStarted: {
      if (!cp.stdinEnabled)
        return
      cp.write(cp.pendingText)
      cp.pendingText = ""
      cp.stdinEnabled = false
    }
  }

  // 1. make the data dir  2. load history  3. start watching
  Process {
    command: ["mkdir", "-p", "-m", "700", store.dir]
    running: true
    onExited: file.path = store.dir + "/history.json"
  }

  FileView {
    id: file

    atomicWrites: true
    onLoaded: {
      try {
        const d = JSON.parse(file.text())
        store.entries = Array.isArray(d.entries) ? d.entries : []
      } catch (e) {
        store.entries = []
      }
      watch.running = true
    }
    onLoadFailed: watch.running = true // no history file yet
  }

  Process {
    id: watch

    command: ["setpriv", "--pdeathsig", "TERM", "wl-paste", "--watch", "bash", Quickshell.shellPath("capture.sh"), store.dir]
    onExited: retry.restart()

    stdout: SplitParser {
      onRead: line => {
        try {
          store.add(JSON.parse(line))
        } catch (e) {
          console.warn("clipboard: unreadable capture line:", e)
        }
      }
    }
    // a dead watcher silently stops the history

  }

  Timer {
    id: retry

    interval: 3000
    onTriggered: watch.running = true
  }
}
