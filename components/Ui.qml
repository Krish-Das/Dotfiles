import QtQuick
import qs.theme

QtObject {
  component Icon: Text {
    property bool fill: false

    color: Theme.content
    font.family: Theme.iconFont
    font.features: ({
        "liga": 1
      })
    font.pixelSize: 20
    font.variableAxes: fill ? ({
        "FILL": 1
      }) : ({})
    horizontalAlignment: Text.AlignHCenter
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
  }
  component Label: Text {
    color: Theme.content
    elide: Text.ElideRight
    font.family: Theme.textFont
    font.pixelSize: 14
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
  }
}
