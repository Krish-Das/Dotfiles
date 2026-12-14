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
  property bool keepSelection: false
  property int savedIndex: 0
  property string savedId: ""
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

  function targetIndex() {
    if (win.keepSelection) {
      const byId = win.indexForId(win.savedId)
      if (byId >= 0)
        return byId

      let i = Math.min(win.savedIndex, win.shown.length - 1)
      while (i >= 0 && !win.isSelectable(i))
        i--
      if (i >= 0)
        return i

      for (let j = 0; j < win.shown.length; j++)
        if (win.isSelectable(j)) {
          return j
        }
      return -1
    }
    return win.firstSelectable()
  }

  function syncSelection() {
    list.currentIndex = win.targetIndex()
    win.keepSelection = false
    win.savedId = ""
    if (list.currentIndex >= 0)
      list.positionViewAtIndex(list.currentIndex, ListView.Contain)
  }

  function deleteCurrent() {
    const e = win.current
    if (!e)
      return
    win.savedIndex = list.currentIndex
    win.savedId = e.id
    win.keepSelection = true
    win.store.remove(e.id)
  }

  function togglePinCurrent() {
    const e = win.current
    if (!e)
      return
    win.savedIndex = list.currentIndex
    win.savedId = e.id
    win.keepSelection = true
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
    win.keepSelection = false
    win.visible = true
    Qt.callLater(win.syncSelection)
  }

  function closeLauncher() {
    win.visible = false
  }

  function toggleLauncher() {
    win.visible ? closeLauncher() : openLauncher()
  }

  onShownChanged: win.syncSelection()
  visible: false
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "qs-clipboard"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: win.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  onVisibleChanged: {
    if (visible)
      input.forceActiveFocus()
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
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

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
