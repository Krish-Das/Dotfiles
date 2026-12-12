import QtQuick

// Bar module: icon, optional text, tinted by a state color.
Rectangle {
  id: root
  property string iconName: ""
  property string text: ""
  property color tone: Theme.content
  property bool active: false
  property bool showHover: true
  signal clicked

  implicitHeight: parent.height - 6
  implicitWidth: row.implicitWidth + 12
  radius: Theme.radiusSm
  color: (root.showHover && mouse.containsMouse) || root.active ? Qt.alpha(Theme.content, 0.1) : "transparent"

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 6
    Icon {
      name: root.iconName
      color: root.tone
      anchors.verticalCenter: parent.verticalCenter
    }
    Label {
      visible: root.text !== ""
      text: root.text
      color: root.tone
      width: Math.min(implicitWidth, 160)
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
