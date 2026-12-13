import QtQuick
import QtQuick.Controls as QC
import QtQuick.Layouts
import "Model.js" as Model

Popup {
  id: root
  onPopupOpened: Net.popupOpen = true
  onPopupClosed: Net.popupOpen = false

  component WifiToggle: Rectangle {
    id: toggle
    property bool checked: false
    signal toggled

    implicitWidth: 40
    implicitHeight: 22
    radius: height / 2
    color: checked ? Theme.accent : Qt.alpha(Theme.content, 0.2)
    opacity: enabled ? 1 : 0.4
    Behavior on color {
      ColorAnimation {
        duration: 120
      }
    }

    Rectangle {
      width: 16
      height: 16
      radius: width / 2
      y: 3
      x: toggle.checked ? toggle.width - width - 3 : 3
      color: toggle.checked ? Theme.surface : Theme.content
      Behavior on x {
        NumberAnimation {
          duration: 120
          easing.type: Easing.OutCubic
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      enabled: toggle.enabled
      cursorShape: Qt.PointingHandCursor
      onClicked: toggle.toggled()
    }
  }

  content: Component {
    ColumnLayout {
      spacing: 10

      // Header
      RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Icon {
          name: Net.icon
          font.pixelSize: 26
          color: Net.connectedNetwork ? Theme.accent : Theme.content
        }
        ColumnLayout {
          Layout.fillWidth: true
          spacing: 0
          Label {
            Layout.fillWidth: true
            text: Net.connectedNetwork ? Net.connectedNetwork.name : "Wi-Fi"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
          }
          Label {
            text: !Net.nmAvailable ? "NetworkManager is not available"
              : !Net.wifiDevice ? "No Wi-Fi adapter found"
              : !Net.wifiHardwareEnabled ? "Blocked by hardware switch"
              : !Net.wifiEnabled ? "Off"
              : Net.connectedNetwork ? "Connected" : "Not connected"
            color: Theme.subdued
            font.pixelSize: 11
          }
        }
        WifiToggle {
          visible: Net.nmAvailable
          checked: Net.wifiEnabled
          enabled: Net.canToggleWifi
          onToggled: Net.toggleWifi()
        }
      }

      // Separator
      Rectangle {
        Layout.fillWidth: true
        height: 1
        color: Qt.alpha(Theme.content, 0.1)
      }

      // Placeholder when there is no list
      Label {
        Layout.fillWidth: true
        visible: text !== ""
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Theme.subdued
        text: !Net.nmAvailable ? "NetworkManager is not available" : !Net.wifiDevice ? "No Wi-Fi adapter found" : !Net.wifiEnabled ? "Wi-Fi is off" : Net.rows.length === 0 ? "Scanning for networks…" : ""
      }

      ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 320)
        visible: Net.nmAvailable && Net.wifiEnabled && Net.rows.length > 0
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: Net.rows
        QC.ScrollBar.vertical: QC.ScrollBar {
          policy: QC.ScrollBar.AsNeeded
        }

        delegate: Item {
          id: d
          required property var modelData
          required property int index
          readonly property bool prompting: Net.promptSsid === modelData.ssid
          readonly property bool hasError: Net.errorSsid === modelData.ssid && Net.errorText !== ""

          width: ListView.view.width
          height: rowRect.height + (prompting ? promptBox.height + 4 : 0)
          onPromptingChanged: if (prompting)
            Qt.callLater(function () {
              list.positionViewAtIndex(d.index, ListView.Contain);
            })

          Rectangle {
            id: rowRect
            width: parent.width
            height: 44
            radius: Theme.radiusSm
            color: rowMouse.containsMouse ? Qt.alpha(Theme.content, 0.08) : d.modelData.connected ? Qt.alpha(Theme.accent, 0.12) : "transparent"

            MouseArea {
              id: rowMouse
              anchors.fill: parent
              hoverEnabled: true
              enabled: !d.modelData.busy
              cursorShape: Qt.PointingHandCursor
              onClicked: Net.activate(d.modelData)
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 10

              Icon {
                name: Model.signalIcon(d.modelData.signal)
                color: d.modelData.connected ? Theme.accent : Theme.content
              }
              ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Label {
                  Layout.fillWidth: true
                  text: d.modelData.ssid
                  font.pixelSize: 14
                  font.bold: d.modelData.connected
                }
                Label {
                  Layout.fillWidth: true
                  visible: text !== ""
                  font.pixelSize: 11
                  color: d.hasError ? Theme.danger : Theme.subdued
                  text: d.hasError ? Net.errorText : d.modelData.busy ? (d.modelData.connected ? "Disconnecting…" : "Connecting…") : d.modelData.connected ? "Connected" : d.modelData.known ? "Saved" : ""
                }
              }
              Icon {
                visible: d.modelData.secured
                name: Model.ICON.lock
                font.pixelSize: 16
                opacity: 0.6
              }
            }
          }

          // Inline password prompt
          Rectangle {
            id: promptBox
            visible: d.prompting
            anchors.top: rowRect.bottom
            anchors.topMargin: 4
            width: parent.width
            height: 36
            radius: Theme.radiusMd
            color: Qt.alpha(Theme.content, 0.06)
            border.width: 1
            border.color: Qt.alpha(Theme.accent, 0.5)

            onVisibleChanged: if (visible) {
              pw.text = "";
              pw.forceActiveFocus();
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 6
              spacing: 4

              QC.TextField {
                id: pw
                Layout.fillWidth: true
                background: null
                placeholderText: "Password"
                placeholderTextColor: Qt.alpha(Theme.content, 0.4)
                color: Theme.content
                selectionColor: Theme.accent
                echoMode: TextInput.Password
                font.family: Theme.textFont
                font.pixelSize: 13
                onAccepted: Net.submitPsk(d.modelData.ssid, text)
                Keys.onEscapePressed: Net.promptSsid = ""
              }
              Repeater {
                model: [
                  {
                    icon: Model.ICON.check,
                    ok: true
                  },
                  {
                    icon: Model.ICON.close,
                    ok: false
                  }
                ]
                delegate: Item {
                  id: pb
                  required property var modelData
                  Layout.preferredWidth: 26
                  Layout.preferredHeight: 26
                  opacity: !modelData.ok || pw.text.length > 0 ? 1 : 0.35
                  Icon {
                    anchors.centerIn: parent
                    name: pb.modelData.icon
                    font.pixelSize: 18
                    color: pbMouse.containsMouse && pb.modelData.ok ? Theme.accent : Theme.content
                  }
                  MouseArea {
                    id: pbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !pb.modelData.ok || pw.text.length > 0
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pb.modelData.ok ? Net.submitPsk(d.modelData.ssid, pw.text) : Net.promptSsid = ""
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
