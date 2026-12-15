import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../clipboard" as Clipboard
import ".."

Scope {
  id: weatherScope

  property string weatherIcon: "cloud"
  property string weatherLocation: ""
  property string weatherText: "..."

  function iconFor(cond) {
    const c = cond.toLowerCase()
    if (c.includes("thunder"))
      return "thunderstorm"
    if (c.includes("snow") || c.includes("sleet") || c.includes("blizzard") || c.includes("ice"))
      return "weather_snowy"
    if (c.includes("rain") || c.includes("drizzle") || c.includes("shower"))
      return "rainy"
    if (c.includes("fog") || c.includes("mist") || c.includes("haze"))
      return "foggy"
    if (c.includes("partly"))
      return "partly_cloudy_day"
    if (c.includes("cloud") || c.includes("overcast"))
      return "cloud"
    if (c.includes("sunny") || c.includes("clear"))
      return "sunny"
    return "cloud"
  }

  PanelWindow {
    id: weatherPanel

    readonly property int padX: 8
    readonly property int padY: 4

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-test"
    color: "transparent"
    implicitHeight: weatherCard.implicitHeight
    implicitWidth: weatherCard.implicitWidth

    anchors {
      right: true
      top: true
    }

    margins {
      right: 16
      top: 52
    }

    Clipboard.Theme {
      id: clipboardTheme
    }

    Rectangle {
      id: weatherCard

      color: clipboardTheme.light2
      implicitHeight: 100
      implicitWidth: 155
      radius: 12

      Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        layer.enabled: true
        source: "cloud.jpg"

        layer.effect: MultiEffect {
          maskEnabled: true
          maskSource: cardMask
        }
      }

      Rectangle {
        id: cardMask

        anchors.fill: parent
        layer.enabled: true
        radius: 12
        visible: false
      }

      RowLayout {
        id: weatherRow

        anchors.centerIn: parent
        anchors.verticalCenterOffset: -4
        spacing: 4

        Icon {
          Layout.alignment: Qt.AlignVCenter
          Layout.leftMargin: -8
          color: clipboardTheme.light1
          font.pixelSize: 26
          font.weight: 600
          text: weatherScope.weatherIcon
        }

        Label {
          Layout.alignment: Qt.AlignVCenter
          color: clipboardTheme.light1
          font.pixelSize: 22
          font.weight: 600
          text: weatherScope.weatherText
        }
      }

      Label {
        id: locationLabel

        Layout.alignment: Qt.AlignHCenter
        color: clipboardTheme.light2
        elide: Text.ElideRight
        font.capitalization: Font.AllUppercase
        font.family: Theme.monoFont
        font.pixelSize: 13
        font.weight: 600
        text: weatherScope.weatherLocation

        anchors {
          horizontalCenter: parent.horizontalCenter
          top: weatherRow.bottom
          topMargin: 2
        }
      }
    }
  }

  Process {
    id: weatherProc

    command: ["curl", "-sf", "--max-time", "10", "wttr.in/Raiganj?format=%C|%t|%l"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        const parts = this.text.trim().split("|")
        if (parts.length === 3) {
          weatherScope.weatherIcon = weatherScope.iconFor(parts[0])
          weatherScope.weatherText = parts[1]
          weatherScope.weatherLocation = parts[2].split(",")[0]
        }
      }
    }
  }

  Timer {
    id: weatherTimer

    interval: 600000 // Update every 10 minutes (in milliseconds)
    repeat: true
    running: true

    onTriggered: weatherProc.running = true
  }
}
