pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "BatteryModel.js" as Model
import qs.theme

Singleton {
  id: root

  readonly property bool charging: present && device.state === states.Charging
  readonly property bool critical: discharging && percent <= 10
  readonly property var device: UPower.displayDevice
  readonly property bool discharging: present && device.state === states.Discharging
  readonly property bool holding: Model.isHolding(device, limitEnabled, states)
  readonly property string iconName: Model.iconName(percent, {
    holding: holding,
    charging: charging,
    critical: critical
  })

  // Set by the probe below; UPower's QML module has no charge-limit property.
  property bool limitEnabled: false
  readonly property bool low: discharging && percent <= 20
  readonly property int percent: Model.percent(device)
  readonly property bool present: !!device && device.isPresent
  readonly property var states: ({
      Charging: UPowerDeviceState.Charging,
      Discharging: UPowerDeviceState.Discharging,
      PendingDischarge: UPowerDeviceState.PendingDischarge
    })
  readonly property color tone: {
    switch (Model.toneName({
      holding: holding,
      critical: critical,
      low: low
    })) {
    case "success":
      return Theme.success
    // your green token
    case "danger":
      return Theme.danger
    case "caution":
      return Theme.caution
    default:
      return Theme.content
    }
  }

  function refreshLimit() {
    if (!limitProcess.running)
      limitProcess.running = true
  }

  Process {
    id: limitProcess

    command: ["sh", "-c", ['for p in $(busctl --no-pager tree --list org.freedesktop.UPower); do', '  case $p in */devices/battery_*) ;; *) continue ;; esac', '  busctl --json=short get-property org.freedesktop.UPower "$p" org.freedesktop.UPower.Device ChargeThresholdEnabled 2>/dev/null', 'done'].join("\n")]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: root.limitEnabled = Model.parseLimitEnabled(text)
    }
  }

  Timer {
    interval: 30000
    repeat: true
    running: true
    triggeredOnStart: true

    onTriggered: root.refreshLimit()
  }

  Connections {
    function onStateChanged() {
      root.refreshLimit()
    }

    target: UPower.displayDevice
  }

  Connections {
    function onOnBatteryChanged() {
      root.refreshLimit()
    }

    target: UPower
  }
}
