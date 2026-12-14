import QtQuick

// Material Symbols ligature by name.
Text {
  property string name: ""
  text: name
  textFormat: Text.PlainText
  color: "white"
  font.family: "Material Symbols Rounded"
  font.pixelSize: 20
  horizontalAlignment: Text.AlignHCenter
  verticalAlignment: Text.AlignVCenter
  font.features: ({
      liga: 1
    })
  renderType: Text.NativeRendering
}
