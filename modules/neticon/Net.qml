pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import "NetModel.js" as Model
import qs.config

Singleton {
  id: root

  readonly property bool connecting: devices.some(d => d.state === ConnectionState.Connecting)
  readonly property var devices: Networking.devices.values
  readonly property string icon: view.icon
  // Captive portal, or a link with no route to the internet.
  readonly property bool limited: Networking.connectivity === NetworkConnectivity.Portal || Networking.connectivity === NetworkConnectivity.Limited
  readonly property string tone: view.tone
  readonly property var view: Model.netView({
    wired: wired,
    strength: wifiNetwork ? wifiNetwork.signalStrength : null,
    connecting: connecting,
    limited: limited,
    wifiEnabled: Networking.wifiEnabled
  })
  readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
  readonly property var wifiNetwork: wifiDevice?.networks.values.find(n => n.connected) ?? null
  readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)

  onWifiNetworkChanged: if (Config.debug)
    console.log("wifi", wifiNetwork ? wifiNetwork.signalStrength : "none", typeof (wifiNetwork ? wifiNetwork.signalStrength : 0))

  // Clear the warning soon after a portal login or an outage ends.
  Timer {
    interval: 15000
    repeat: true
    running: root.limited && Networking.canCheckConnectivity

    onTriggered: Networking.checkConnectivity()
  }
}
