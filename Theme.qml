pragma Singleton
import QtQuick
import Quickshell

Singleton {
  // Tokens: surface, content, subdued, accent, caution, danger.
  // Opacity is one value; subdued is derived from it.
  readonly property real dim: 0.55
  readonly property color surface: "#1e1e2e"
  readonly property color content: "#cdd6f4"
  readonly property color subdued: Qt.alpha(content, dim)
  readonly property color accent: "#89b4fa"
  readonly property color success: "#8ff0a4"
  readonly property color caution: "#f9e2af"
  readonly property color danger: "#f38ba8"

  readonly property real radiusSm: 4
  readonly property real radiusMd: 6
  readonly property real radiusLg: 10

  readonly property string iconFont: "Material Symbols Rounded"
  readonly property string textFont: "SF Pro Text" // Qt.application.font.family
  readonly property string monoFont: "JetBrainsMono Nerd Font"

  // Blue
  readonly property color blue1: "#99c1f1"
  readonly property color blue2: "#62a0ea"
  readonly property color blue3: "#3584e4"
  readonly property color blue4: "#1c71d8"
  readonly property color blue5: "#1a5fb4"

  // Green
  readonly property color green1: "#8ff0a4"
  readonly property color green2: "#57e389"
  readonly property color green3: "#33d17a"
  readonly property color green4: "#2ec27e"
  readonly property color green5: "#26a269"

  // Yellow
  readonly property color yellow1: "#f9f06b"
  readonly property color yellow2: "#f8e45c"
  readonly property color yellow3: "#f6d32d"
  readonly property color yellow4: "#f5c211"
  readonly property color yellow5: "#e5a50a"

  // Orange
  readonly property color orange1: "#ffbe6f"
  readonly property color orange2: "#ffa348"
  readonly property color orange3: "#ff7800"
  readonly property color orange4: "#e66100"
  readonly property color orange5: "#c64600"

  // Red
  readonly property color red1: "#f66151"
  readonly property color red2: "#ed333b"
  readonly property color red3: "#e01b24"
  readonly property color red4: "#c01c28"
  readonly property color red5: "#a51d2d"

  // Purple
  readonly property color purple1: "#dc8add"
  readonly property color purple2: "#c061cb"
  readonly property color purple3: "#9141ac"
  readonly property color purple4: "#813d9c"
  readonly property color purple5: "#613583"

  // Brown
  readonly property color brown1: "#cdab8f"
  readonly property color brown2: "#b5835a"
  readonly property color brown3: "#986a44"
  readonly property color brown4: "#865e3c"
  readonly property color brown5: "#63452c"

  // Light
  readonly property color light1: "#ffffff"
  readonly property color light2: "#f6f5f4"
  readonly property color light3: "#deddda"
  readonly property color light4: "#c0bfbc"
  readonly property color light5: "#9a9996"

  // Dark
  readonly property color dark1: "#77767b"
  readonly property color dark2: "#5e5c64"
  readonly property color dark3: "#3d3846"
  readonly property color dark4: "#241f31"
  readonly property color dark5: "#000000"
}
