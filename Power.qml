pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
  readonly property string icon: {
    if (!ready)
      return "";
    if (percentage > 90)
      return "battery_android_full";
    if (percentage > 80)
      return "battery_android_6";
    if (percentage > 70)
      return "battery_android_5";
    if (percentage > 60)
      return "battery_android_4";
    if (percentage > 50)
      return "battery_android_3";
    if (percentage > 40)
      return "battery_android_2";
    if (percentage > 15)
      return "battery_android_1";
    return "battery_android_0";
  }
  readonly property real percentage: ready ? UPower.displayDevice.percentage * 100 : 0
  readonly property bool ready: UPower.displayDevice.ready
  readonly property color tone: {
    if (!ready)
      return Theme.content;
    const p = percentage;
    if (p <= 10)
      return Theme.danger;
    if (p <= 20)
      return Theme.caution;
    return Theme.content;
  }
}
