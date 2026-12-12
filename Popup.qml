import QtQuick
import QtQuick.Layouts
import Quickshell

// Shared popup base: anchored card, outside-click and Esc dismiss.
// Content goes in `content` (a Component) so it is built once, on first show.
PopupWindow {
  id: root
  required property Item anchorItem
  property Component content: null
  property bool barAtBottom: true
  property int popupWidth: 340
  property int gap: 6
  property double _lastClosed: 0
  signal popupOpened()
  signal popupClosed()

  // A click on the button while open first dismisses via the focus grab;
  // ignore the click that follows so it doesn't reopen.
  function toggle() {
    if (visible) visible = false
    else if (Date.now() - _lastClosed > 250) visible = true
  }

  anchor.item: anchorItem
  anchor.edges: barAtBottom ? Edges.Top : Edges.Bottom
  anchor.gravity: barAtBottom ? Edges.Top : Edges.Bottom
  anchor.adjustment: PopupAdjustment.Slide
  grabFocus: true
  color: "transparent"
  implicitWidth: popupWidth
  implicitHeight: card.height + gap

  onVisibleChanged: {
    if (visible) popupOpened()
    else { _lastClosed = Date.now(); popupClosed() }
  }

  FocusScope {
    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: root.visible = false

    Rectangle {
      id: card
      width: parent.width
      y: root.barAtBottom ? 0 : root.gap
      height: body.implicitHeight + 28
      radius: Theme.radiusLg
      color: Theme.surface
      border.width: 1
      border.color: Qt.alpha(Theme.content, 0.12)

      Loader {
        id: body
        anchors.fill: parent
        anchors.margins: 14
        sourceComponent: root.content
      }
    }
  }
}
