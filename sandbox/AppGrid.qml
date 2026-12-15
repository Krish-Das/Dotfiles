import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../clipboard" as Clipboard

Scope {
  id: appGridScope

  function iconFor(windowClass) {
    const entry = DesktopEntries.heuristicLookup(windowClass)
    return Quickshell.iconPath(entry?.icon ?? windowClass.toLowerCase(), "application-x-executable")
  }

  PanelWindow {
    id: appGridPanel

    readonly property int padX: 8
    readonly property int padY: 4

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-test"
    color: "transparent"
    implicitHeight: appGridCard.implicitHeight
    implicitWidth: appGridCard.implicitWidth

    anchors {
      right: true
      top: true
    }

    margins {
      right: 16
      top: 160
    }

    Clipboard.Theme {
      id: clipboardTheme
    }

    Rectangle {
      id: appGridCard

      color: "transparent"
      implicitHeight: appGrid.height
      implicitWidth: 155

      GridLayout {
        id: appGrid

        columnSpacing: 6
        columns: 4
        rowSpacing: 6
        uniformCellWidths: true

        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
        }

        Repeater {
          model: ["helium-browser", "com.mitchellh.ghostty", "org.gnome.Nautilus", "kitty", "org.gnome.clocks", "org.gnome.Calculator", "org.gnome.Weather", "org.gnome.Calendar"]

          Image {
            Layout.fillWidth: true
            Layout.preferredHeight: width
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
            source: Quickshell.iconPath(modelData, "application-x-executable")
            sourceSize: Qt.size(72, 72)   // fixed 2x of the cell size so it stays sharp on HiDPI
          }
        }
      }
    }
  }
}
