pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland
import "../clipboard" as Clipboard
import ".."

Scope {
  id: mediaScope

  PanelWindow {
    id: mediaPanel

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-test"
    color: "transparent"
    implicitHeight: mediaCard.implicitHeight
    implicitWidth: mediaCard.implicitWidth

    anchors {
      right: true
      top: true
    }

    margins {
      right: 16
      top: 250
    }

    Clipboard.Theme {
      id: clipboardTheme
    }

    Rectangle {
      id: mediaCard

      readonly property int cardRadius: 12
      readonly property int iconSize: 24
      readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null

      color: clipboardTheme.light2
      implicitHeight: 80
      implicitWidth: 155
      radius: mediaCard.cardRadius

      Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        layer.enabled: true
        source: mediaCard.player?.trackArtUrl ?? ""

        layer.effect: MultiEffect {
          maskEnabled: true
          maskSource: mediaCardMask
        }
      }

      Rectangle {
        id: mediaCardMask

        anchors.fill: parent
        layer.enabled: true
        radius: mediaCard.cardRadius
        visible: false
      }

      Rectangle {
        anchors.fill: parent
        radius: mediaCard.cardRadius

        gradient: Gradient {
          GradientStop {
            color: Qt.alpha("black", 0.1)
            position: 0
          }

          GradientStop {
            color: Qt.alpha("black", 0.75)
            position: 1
          }
        }
      }

      ColumnLayout {
        anchors.centerIn: parent
        spacing: 6

        Item {
          id: titleClip

          readonly property real overflow: Math.max(0, titleText.implicitWidth - width)

          Layout.alignment: Qt.AlignHCenter
          Layout.preferredHeight: titleText.implicitHeight
          Layout.preferredWidth: Math.min(titleText.implicitWidth, mediaCard.width - 16)
          clip: true

          Label {
            id: titleText

            color: clipboardTheme.light2
            font.pixelSize: 14
            font.weight: 600
            text: mediaCard.player ? `${mediaCard.player.trackTitle} — ${mediaCard.player.trackArtist}` : "No media"
            x: 0

            SequentialAnimation on x {
              loops: Animation.Infinite
              running: titleClip.overflow > 0

              PauseAnimation {
                duration: 1000
              }

              NumberAnimation {
                duration: titleClip.overflow * 25
                easing.type: Easing.InOutQuad
                to: -titleClip.overflow
              }

              PauseAnimation {
                duration: 1000
              }

              NumberAnimation {
                duration: titleClip.overflow * 25
                easing.type: Easing.InOutQuad
                to: 0
              }
            }
          }
        }

        RowLayout {
          Layout.alignment: Qt.AlignHCenter
          Layout.bottomMargin: -8
          spacing: 12

          Icon {
            color: clipboardTheme.light2
            fill: true
            font.pixelSize: mediaCard.iconSize
            text: "skip_previous"

            MouseArea {
              anchors.fill: parent

              onClicked: mediaCard.player?.previous()
            }
          }

          Icon {
            color: clipboardTheme.light2
            fill: true
            font.pixelSize: mediaCard.iconSize
            text: mediaCard.player?.playbackState === MprisPlaybackState.Playing ? "pause" : "play_arrow"

            MouseArea {
              anchors.fill: parent

              onClicked: mediaCard.player?.togglePlaying()
            }
          }

          Icon {
            color: clipboardTheme.light2
            fill: true
            font.pixelSize: mediaCard.iconSize
            text: "skip_next"

            MouseArea {
              anchors.fill: parent

              onClicked: mediaCard.player?.next()
            }
          }
        }
      }
    }
  }
}
