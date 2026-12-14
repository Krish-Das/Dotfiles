import QtQuick

// The one and only color scheme.
QtObject {
  readonly property color bg: "#202126"
  readonly property color border: Qt.alpha(dark3, 0.8)
  readonly property color text: "#f2f2f5"
  readonly property color subdued: "#92939d"
  readonly property color accent: "#ff9f0a"
  readonly property color selection: "#343239"
  readonly property int radius: 12

  readonly property real radiusSm: 4
  readonly property real radiusMd: 6
  readonly property real radiusLg: 10

  readonly property string iconFont: "Material Symbols Rounded"
  readonly property string font: "SF Pro Text"
  readonly property string textFont: font
  readonly property string monoFont: "JetBrainsMono Nerd Font"

  // Blue
  readonly property color blue1: "#a8c7fa"
  readonly property color blue2: "#8ab4f8"
  readonly property color blue3: "#669df6"
  readonly property color blue4: "#4285f4"
  readonly property color blue5: "#3367d6"

  // Green
  readonly property color green1: "#a8e6b0"
  readonly property color green2: "#86d993"
  readonly property color green3: "#65c878"
  readonly property color green4: "#45b85f"
  readonly property color green5: "#319b4b"

  // Yellow
  readonly property color yellow1: "#ffe08a"
  readonly property color yellow2: "#ffd166"
  readonly property color yellow3: "#ffc247"
  readonly property color yellow4: "#f2ad2e"
  readonly property color yellow5: "#d9911c"

  // Orange
  readonly property color orange1: "#ffd09a"
  readonly property color orange2: "#ffb454"
  readonly property color orange3: "#ff9f0a"
  readonly property color orange4: "#e88900"
  readonly property color orange5: "#c66f00"

  // Red
  readonly property color red1: "#ffb4ab"
  readonly property color red2: "#ff8a80"
  readonly property color red3: "#f66b65"
  readonly property color red4: "#d94b4b"
  readonly property color red5: "#b9373b"

  // Purple
  readonly property color purple1: "#e2c2ff"
  readonly property color purple2: "#d0a5f5"
  readonly property color purple3: "#b784e0"
  readonly property color purple4: "#9d66c7"
  readonly property color purple5: "#784a9e"

  // Brown
  readonly property color brown1: "#d7b89b"
  readonly property color brown2: "#bc9470"
  readonly property color brown3: "#9d7657"
  readonly property color brown4: "#805d43"
  readonly property color brown5: "#624632"

  // Light
  readonly property color light1: "#ffffff"
  readonly property color light2: "#f5f5f7"
  readonly property color light3: "#d1d1d6"
  readonly property color light4: "#aeaeb5"
  readonly property color light5: "#8e8e95"

  // Dark
  readonly property color dark1: "#777880"
  readonly property color dark2: "#505158"
  readonly property color dark3: "#383940"
  readonly property color dark4: "#292a30"
  readonly property color dark5: "#17181c"
}
