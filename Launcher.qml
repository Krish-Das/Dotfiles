import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Full-screen transparent overlay with a centered card:
// search on top, history list on the left, preview on the right.
PanelWindow {
  id: win

  required property var store
  property string query: ""
  property real now: Date.now()
  // Entry to highlight after the next list rebuild (set by delete / pin).
  property string pendingId: ""
  // Guards the ListView currentIndex correction while syncSelection is nudging.
  property bool selectionBusy: false
  // Flat list model: section headers + entries. Headers are not selectable.
  readonly property var shown: {
    const q = win.query.trim().toLowerCase()
    const all = win.store.entries
    const pinned = []
    const rest = []
    for (let i = 0; i < all.length; i++) {
      const e = all[i]
      if (!win.matches(e, q))
        continue
      if (e.pinned)
        pinned.push(e)
      else
        rest.push(e)
    }
    const out = []
    if (pinned.length > 0) {
      out.push({
        kind: "header",
        title: "Pinned"
      })
      for (let i = 0; i < pinned.length; i++)
        out.push({
          kind: "entry",
          entry: pinned[i]
        })
      if (rest.length > 0)
        out.push({
          kind: "header",
          title: "Clipboard"
        })
    }
    for (let i = 0; i < rest.length; i++)
      out.push({
        kind: "entry",
        entry: rest[i]
      })
    return out
  }
  readonly property var current: {
    const item = list.currentIndex >= 0 && list.currentIndex < win.shown.length ? win.shown[list.currentIndex] : null
    return item && item.kind === "entry" ? item.entry : null
  }
  // Rows of the "Information" block under the preview.
  readonly property var info: {
    const e = win.current
    if (!e)
      return []

    const rows = []
    if (e.type === "image") {
      rows.push({
        k: "Type",
        v: "Image (" + e.mime + ")"
      })
      if (previewImage.status === Image.Ready)
        rows.push({
          k: "Dimensions",
          v: previewImage.implicitWidth + " × " + previewImage.implicitHeight
        })
    } else {
      rows.push({
        k: "Type",
        v: "Text"
      })
      if (!e.path)
        rows.push({
          k: "Characters",
          v: String(e.text.length)
        })
    }
    rows.push({
      k: "Size",
      v: win.fmtSize(e.bytes)
    })
    rows.push({
      k: "Copied",
      v: win.ago(e.time)
    })
    return rows
  }

  function matches(e, q) {
    if (!q)
      return true

    return e.type === "image" ? ("image " + e.mime).indexOf(q) >= 0 : e.text.toLowerCase().indexOf(q) >= 0
  }

  function fmtSize(b) {
    if (b < 1024)
      return b + " B"

    if (b < 1024 * 1024)
      return (b / 1024).toFixed(1) + " KB"

    return (b / 1024 / 1024).toFixed(1) + " MB"
  }

  function ago(t) {
    const s = Math.max(0, Math.round((win.now - t) / 1000))
    if (s < 60)
      return "just now"

    if (s < 3600)
      return Math.floor(s / 60) + " min ago"

    if (s < 86400)
      return Math.floor(s / 3600) + " h ago"

    return Math.floor(s / 86400) + " d ago"
  }

  function label(e) {
    if (e.type === "image")
      return "Image · " + e.mime.split("/")[1] + " · " + win.fmtSize(e.bytes)

    return e.text.substring(0, 200).replace(/\s+/g, " ").trim()
  }

  function choose(e) {
    if (!e)
      return
    win.store.copy(e)
    win.closeLauncher()
  }

  function isSelectable(i) {
    return i >= 0 && i < win.shown.length && win.shown[i].kind === "entry"
  }

  function firstSelectable() {
    for (let i = 0; i < win.shown.length; i++)
      if (win.isSelectable(i)) {
        return i
      }
    return -1
  }

  function nextSelectable(from, step) {
    let i = from
    while (true) {
      i += step
      if (i < 0 || i >= win.shown.length)
        return from

      if (win.isSelectable(i))
        return i
    }
  }

  function indexForId(id) {
    if (!id)
      return -1

    for (let i = 0; i < win.shown.length; i++) {
      const item = win.shown[i]
      if (item.kind === "entry" && item.entry.id === id)
        return i
    }
    return -1
  }

  // Id of the entry to highlight once entry `i` is gone: next, else previous.
  function neighborId(i) {
    for (let j = i + 1; j < win.shown.length; j++)
      if (win.isSelectable(j))
        return win.shown[j].entry.id
    for (let j = i - 1; j >= 0; j--)
      if (win.isSelectable(j))
        return win.shown[j].entry.id
    return ""
  }

  // Scroll entry `i` into view, plus the section header right above it.
  function reveal(i) {
    list.positionViewAtIndex(i, ListView.Contain)
    if (i > 0 && !win.isSelectable(i - 1))
      list.positionViewAtIndex(i - 1, ListView.Contain)
  }

  function syncSelection() {
    const byId = win.indexForId(win.pendingId)
    const target = byId >= 0 ? byId : win.firstSelectable()
    win.pendingId = ""
    win.selectionBusy = true
    // Force the change so bindings/preview refresh even when the index value
    // is unchanged (e.g. first open after ListView resets while hidden).
    if (list.currentIndex === target)
      list.currentIndex = -1

    list.currentIndex = target
    if (list.currentIndex >= 0)
      win.reveal(list.currentIndex)

    win.selectionBusy = false
  }

  function deleteCurrent() {
    const e = win.current
    if (!e)
      return
    win.pendingId = win.neighborId(list.currentIndex)
    win.store.remove(e.id)
  }

  function togglePinCurrent() {
    const e = win.current
    if (!e)
      return
    win.pendingId = e.id
    win.store.togglePin(e.id)
  }

  function openLauncher() {
    // Show on the monitor that has focus (falls back to the default screen).
    const m = Hyprland.focusedMonitor
    if (m) {
      for (let i = 0; i < Quickshell.screens.length; i++) {
        if (Quickshell.screens[i].name === m.name) {
          win.screen = Quickshell.screens[i]
          break
        }
      }
    }
    win.query = ""
    input.text = ""
    win.now = Date.now()
    win.pendingId = ""
    list.currentIndex = -1
    win.visible = true
    Qt.callLater(win.syncSelection)
  }

  function closeLauncher() {
    win.visible = false
  }

  function toggleLauncher() {
    win.visible ? closeLauncher() : openLauncher()
  }

  // Deferred: the ListView resets its own currentIndex when the model changes.
  onShownChanged: Qt.callLater(win.syncSelection)
  visible: false
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "qs-clipboard"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: win.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  onVisibleChanged: {
    if (visible) {
      input.forceActiveFocus()
      Qt.callLater(win.syncSelection)
    }
  }

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  Theme {
    id: theme
  }

  // Click outside the card to close.
  MouseArea {
    anchors.fill: parent
    onClicked: win.closeLauncher()
  }

  Rectangle {
    // swallow clicks on the card

    id: card

    anchors.centerIn: parent
    width: Math.min(900, parent.width - 80)
    height: Math.min(520, parent.height - 80)
    radius: theme.radiusLg
    color: Qt.alpha(theme.bg, 0.97)
    border.color: Qt.alpha(theme.border, 0.95)
    border.width: 1

    MouseArea {
      anchors.fill: parent
    }

    // --- search ---
    Item {
      id: search

      height: 52

      anchors {
        top: parent.top
        left: parent.left
        right: parent.right
      }

      TextInput {
        id: input

        verticalAlignment: TextInput.AlignVCenter
        color: theme.text
        selectionColor: theme.accent
        font.family: theme.textFont
        font.pixelSize: 17
        clip: true
        focus: true
        onTextChanged: win.query = text
        Keys.onPressed: event => {
          const ctrl = event.modifiers & Qt.ControlModifier
          if (event.key === Qt.Key_Escape) {
            win.closeLauncher()
          } else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_N)) {
            list.currentIndex = win.nextSelectable(list.currentIndex, 1)
          } else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) {
            list.currentIndex = win.nextSelectable(list.currentIndex, -1)
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            win.choose(win.current)
          } else if (ctrl && event.key === Qt.Key_P) {
            win.togglePinCurrent()
          } else if (ctrl && event.key === Qt.Key_D) {
            if (event.modifiers & Qt.ShiftModifier)
              win.store.clear()
            else
              win.deleteCurrent()
          } else {
            return
          }
          event.accepted = true
        }

        anchors {
          fill: parent
          leftMargin: 18
          rightMargin: 18
        }

        Label {
          visible: input.text === ""
          anchors.verticalCenter: parent.verticalCenter
          text: "Search clipboard history…"
          color: theme.subdued
          font.pixelSize: 17
        }
      }
    }

    Rectangle {
      id: divider

      height: 1
      color: theme.border

      anchors {
        top: search.bottom
        left: parent.left
        right: parent.right
      }
    }

    // --- body: list | preview ---
    Item {
      id: body

      anchors {
        top: divider.bottom
        bottom: footer.top
        left: parent.left
        right: parent.right
      }

      ListView {
        id: list

        width: 320
        model: win.shown
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        onCurrentIndexChanged: {
          // ListView can reset currentIndex when the model/visibility changes.
          // Never leave selection on a header, and don't leave it empty on open.
          if (win.visible && !win.selectionBusy) {
            if (list.currentIndex < 0) {
              const target = win.firstSelectable()
              if (target >= 0) {
                list.currentIndex = target
                return
              }
            } else if (!win.isSelectable(list.currentIndex)) {
              const next = win.nextSelectable(list.currentIndex, 1)
              const fixed = next !== list.currentIndex ? next : win.nextSelectable(list.currentIndex, -1)
              if (fixed !== list.currentIndex) {
                list.currentIndex = fixed
                return
              }
            }
          }
          if (list.currentIndex >= 0)
            win.reveal(list.currentIndex)
        }
        // The layer-shell window only gets its size after the first show, so
        // re-reveal once the list has its real height.
        onHeightChanged: {
          if (win.visible && list.currentIndex >= 0)
            win.reveal(list.currentIndex)
        }
        onCountChanged: {
          if (win.visible && !win.selectionBusy && (list.currentIndex < 0 || !win.isSelectable(list.currentIndex)))
            Qt.callLater(win.syncSelection)
        }

        anchors {
          top: parent.top
          bottom: parent.bottom
          left: parent.left
          margins: 8
        }

        delegate: Item {
          required property var modelData
          required property int index

          width: ListView.view.width
          height: modelData.kind === "header" ? 28 : 36

          Rectangle {
            anchors.fill: parent
            visible: modelData.kind === "entry"
            radius: 8
            color: list.currentIndex === index ? theme.selection : "transparent"
          }

          Label {
            visible: modelData.kind === "header"
            text: modelData.title || ""
            textFormat: Text.PlainText
            color: theme.subdued
            font.pixelSize: 11
            font.family: theme.font

            anchors {
              left: parent.left
              leftMargin: 10
              verticalCenter: parent.verticalCenter
            }
          }

          RowLayout {
            visible: modelData.kind === "entry"
            spacing: 8

            anchors {
              left: parent.left
              right: parent.right
              verticalCenter: parent.verticalCenter
              leftMargin: 12
              rightMargin: 12
            }

            Text {
              Layout.fillWidth: true
              text: modelData.kind === "entry" ? win.label(modelData.entry) : ""
              textFormat: Text.PlainText
              color: theme.text
              font.family: theme.textFont
              font.pixelSize: 14
              elide: Text.ElideRight
            }

            Icon {
              visible: modelData.kind === "entry" && !!modelData.entry.pinned
              name: "push_pin"
              color: theme.subdued
              font.family: theme.iconFont
              font.pixelSize: 14
              Layout.alignment: Qt.AlignVCenter
            }
          }

          MouseArea {
            anchors.fill: parent
            enabled: modelData.kind === "entry"
            hoverEnabled: true
            onPositionChanged: list.currentIndex = index
            onClicked: win.choose(modelData.entry)
          }
        }
      }

      Rectangle {
        id: vline

        width: 1
        color: theme.border

        anchors {
          top: parent.top
          bottom: parent.bottom
          left: list.right
          leftMargin: 8
        }
      }

      // Preview of the highlighted entry.
      Item {
        id: preview

        visible: win.current !== null

        anchors {
          top: parent.top
          bottom: parent.bottom
          left: vline.right
          right: parent.right
        }

        Item {
          clip: true

          anchors {
            top: parent.top
            bottom: infoBlock.top
            left: parent.left
            right: parent.right
            margins: 14
          }

          Text {
            anchors.fill: parent
            visible: win.current !== null && win.current.type === "text"
            text: win.current && win.current.type === "text" ? win.current.text.substring(0, 5000) : ""
            textFormat: Text.PlainText
            color: theme.text
            font.family: theme.monoFont
            font.pixelSize: 13
            wrapMode: Text.WrapAnywhere
            elide: Text.ElideRight
          }

          Image {
            id: previewImage

            anchors.fill: parent
            visible: win.current !== null && win.current.type === "image"
            source: win.current && win.current.type === "image" ? "file://" + win.current.path : ""
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            cache: false
          }
        }

        Column {
          id: infoBlock

          spacing: 5

          anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 14
          }

          Rectangle {
            width: parent.width
            height: 1
            color: theme.border
          }

          Repeater {
            model: win.info

            delegate: Item {
              required property var modelData

              width: infoBlock.width
              height: 18

              Label {
                anchors.left: parent.left
                text: modelData.k
                color: theme.subdued
                font.pixelSize: 12
              }

              Label {
                anchors.right: parent.right
                text: modelData.v
                textFormat: Text.PlainText
                color: theme.text
                font.pixelSize: 12
              }
            }
          }
        }
      }

      Label {
        anchors.centerIn: preview
        visible: win.shown.length === 0
        text: win.store.entries.length === 0 ? "Copy something and it shows up here." : "No matches"
        color: theme.subdued
        font.pixelSize: 14
      }
    }

    // --- footer ---
    Item {
      id: footer

      height: 30

      anchors {
        bottom: parent.bottom
        left: parent.left
        right: parent.right
      }

      Rectangle {
        height: 1
        color: theme.border

        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
      }

      RowLayout {
        property int fontSize: 14

        spacing: 4

        anchors {
          verticalCenter: parent.verticalCenter
          right: parent.right
          rightMargin: 16
        }

        Icon {
          name: "arrow_upward"
          color: theme.subdued
          font.family: theme.iconFont
          font.pixelSize: parent.fontSize
        }

        Icon {
          name: "arrow_downward"
          color: theme.subdued
          font.family: theme.iconFont
          font.pixelSize: parent.fontSize
        }

        Label {
          text: "navigate"
          color: theme.subdued
          font.family: theme.font
        }

        Item {
          implicitWidth: 8
        }

        Icon {
          name: "keyboard_return"
          color: theme.subdued
          font.family: theme.iconFont
          font.pixelSize: parent.fontSize
        }

        Label {
          text: "copy"
          color: theme.subdued
          font.family: theme.font
        }

        Item {
          implicitWidth: 8
        }

        Label {
          text: "esc  close"
          color: theme.subdued
          font.family: theme.font
        }
      }
    }
  }
}
