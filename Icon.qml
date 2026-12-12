import QtQuick

// Material Symbols ligature by name.
Text {
  property string name: ""
  text: name
  textFormat: Text.PlainText
  color: Theme.content
  font.family: Theme.iconFont
  font.pixelSize: 20
  horizontalAlignment: Text.AlignHCenter
  verticalAlignment: Text.AlignVCenter
  font.features: ({
      "liga": 1
    })
  renderType: Text.NativeRendering
}
