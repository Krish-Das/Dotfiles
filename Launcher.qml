import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Hyprland

// Full-screen transparent overlay with a centered card:
// search on top, history list on the left, preview on the right.
PanelWindow {
  id: win

  required property var store

  property string query: ""
  property real now: Date.now()

  // History filtered by the search box (images match "image" or their mime type).
  readonly property var shown: {
    const q = win.query.trim().toLowerCase()
    const all = win.store.entries
    if (!q)
      return all
    return all.filter(function (e) {
      return e.type === "image" ? ("image " + e.mime).indexOf(q) >= 0 : e.text.toLowerCase().indexOf(q) >= 0
    })
  }
  readonly property var current: list.currentIndex >= 0 && list.currentIndex < win.shown.length ? win.shown[list.currentIndex] : null
  onShownChanged: list.currentIndex = 0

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

  function deleteCurrent() {
    const e = win.current
    if (!e)
      return
    var idx = list.currentIndex
    win.store.remove(e.id)
    // The list resets to the top when the history changes; stay where we were.
    list.currentIndex = Math.min(idx, win.shown.length - 1)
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
    list.currentIndex = 0
    win.visible = true
  }

  function closeLauncher() {
    win.visible = false
  }
  function toggleLauncher() {
    win.visible ? closeLauncher() : openLauncher()
  }

  visible: false
  color: "transparent"
  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "qs-clipboard"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: win.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  onVisibleChanged: if (visible)
    input.forceActiveFocus()

  Theme {
    id: theme
  }

  // Click outside the card to close.
  MouseArea {
    anchors.fill: parent
    onClicked: win.closeLauncher()
  }

  Rectangle {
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
    }   // swallow clicks on the card

    // --- search ---
    Item {
      id: search
      anchors {
        top: parent.top
        left: parent.left
        right: parent.right
      }
      height: 52

      TextInput {
        id: input
        anchors {
          fill: parent
          leftMargin: 18
          rightMargin: 18
        }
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
            list.incrementCurrentIndex()
          } else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_P)) {
            list.decrementCurrentIndex()
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            win.choose(win.current)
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
      anchors {
        top: search.bottom
        left: parent.left
        right: parent.right
      }
      height: 1
      color: theme.border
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
        anchors {
          top: parent.top
          bottom: parent.bottom
          left: parent.left
          margins: 8
        }
        width: 320
        model: win.shown
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

        delegate: Rectangle {
          required property var modelData
          required property int index
          width: ListView.view.width
          height: 36
          radius: 8
          color: ListView.isCurrentItem ? theme.selection : "transparent"

          Text {
            anchors {
              left: parent.left
              right: parent.right
              verticalCenter: parent.verticalCenter
              leftMargin: 12
              rightMargin: 12
            }
            text: win.label(modelData)
            textFormat: Text.PlainText
            color: theme.text
            font.family: theme.textFont
            font.pixelSize: 14
            elide: Text.ElideRight
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: list.currentIndex = index
            onClicked: win.choose(modelData)
          }
        }
      }

      Rectangle {
        id: vline
        anchors {
          top: parent.top
          bottom: parent.bottom
          left: list.right
          leftMargin: 8
        }
        width: 1
        color: theme.border
      }

      // Preview of the highlighted entry.
      Item {
        id: preview
        anchors {
          top: parent.top
          bottom: parent.bottom
          left: vline.right
          right: parent.right
        }
        visible: win.current !== null

        Item {
          anchors {
            top: parent.top
            bottom: infoBlock.top
            left: parent.left
            right: parent.right
            margins: 14
          }
          clip: true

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
          anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 14
          }
          spacing: 5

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
      anchors {
        bottom: parent.bottom
        left: parent.left
        right: parent.right
      }
      height: 30

      Rectangle {
        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
        height: 1
        color: theme.border
      }

      RowLayout {
        anchors {
          verticalCenter: parent.verticalCenter
          right: parent.right
          rightMargin: 16
        }
        spacing: 4
        property int fontSize: 14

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
