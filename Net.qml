pragma Singleton
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Networking
import "Model.js" as Model

// Wi-Fi service: all logic, no rendering.
Singleton {
  id: root

  // ---- what the bar module reads --------------------------------------
  readonly property string icon: Model.barIcon(wifiEnabled, connectedNetwork ? connectedNetwork.signalStrength : null)
  readonly property string label: connectedNetwork && connectedNetwork.name ? connectedNetwork.name : ""
  // connected -> content, connecting -> caution, disconnected / off -> subdued
  readonly property color tone: !wifiEnabled ? Theme.subdued : connecting ? Theme.caution : connectedNetwork ? Theme.content : Theme.subdued

  // ---- what the popup reads / sets ------------------------------------
  property bool popupOpen: false
  property var rows: []
  property string promptSsid: ""
  property string errorSsid: ""
  property string errorText: ""
  readonly property bool nmAvailable: Networking.backend === NetworkBackendType.NetworkManager
  readonly property bool wifiEnabled: Networking.wifiEnabled
  readonly property bool wifiHardwareEnabled: Networking.wifiHardwareEnabled
  readonly property bool canToggleWifi: nmAvailable && wifiHardwareEnabled
  onWifiEnabledChanged: if (!wifiEnabled) promptSsid = ""

  readonly property var wifiDevice: {
    const list = Networking.devices ? Networking.devices.values : [];
    let fallback = null;
    for (let i = 0; i < list.length; i++) {
      const d = list[i];
      if (!d || d.type !== DeviceType.Wifi)
        continue;
      if (d.connected)
        return d;
      if (!fallback)
        fallback = d;
    }
    return fallback;
  }
  readonly property var networkObjects: wifiDevice && wifiDevice.networks ? wifiDevice.networks.values : []
  readonly property var connectedNetwork: {
    const list = networkObjects;
    for (let i = 0; i < list.length; i++)
      if (list[i] && list[i].connected)
        return list[i];
    return null;
  }
  readonly property bool connecting: Model.connecting(networkObjects)

  readonly property var sec: ({
      Open: WifiSecurityType.Open,
      Owe: WifiSecurityType.Owe,
      Wpa2Eap: WifiSecurityType.Wpa2Eap,
      WpaEap: WifiSecurityType.WpaEap
    })
  readonly property var reasons: ({
      NoSecrets: ConnectionFailReason.NoSecrets,
      WifiAuthTimeout: ConnectionFailReason.WifiAuthTimeout,
      WifiNetworkLost: ConnectionFailReason.WifiNetworkLost
    })

  // ---- rows -----------------------------------------------------------
  readonly property string stateKey: Model.stateKey(networkObjects)
  onNetworkObjectsChanged: rebuild()
  onStateKeyChanged: Qt.callLater(rebuild)
  Component.onCompleted: rebuild()

  function rebuild() {
    const next = Model.buildRows(networkObjects, rows, promptSsid !== "", sec);
    if (JSON.stringify(next) !== JSON.stringify(rows))
      rows = next;
  }

  function networkFor(ssid) {
    const list = networkObjects;
    for (let i = 0; i < list.length; i++)
      if (list[i] && list[i].name === ssid)
        return list[i];
    return null;
  }

  function rowFor(ssid) {
    for (let i = 0; i < rows.length; i++)
      if (rows[i].ssid === ssid)
        return rows[i];
    return null;
  }

  // ---- actions --------------------------------------------------------
  function toggleWifi() {
    if (!canToggleWifi)
      return;
    Networking.wifiEnabled = !Networking.wifiEnabled;
  }

  function clearError() {
    errorSsid = "";
    errorText = "";
    errorTimer.stop();
  }
  function showError(ssid, text) {
    errorSsid = ssid;
    errorText = text;
    errorTimer.restart();
  }

  function activate(row) {
    const n = networkFor(row.ssid);
    if (!n)
      return;
    clearError();
    const action = Model.clickAction(row);
    if (action === "disconnect")
      n.disconnect();
    else if (action === "connect")
      n.connect();
    else if (action === "prompt")
      promptSsid = row.ssid;
    else
      showError(row.ssid, "Enterprise network: set it up in NetworkManager first");
  }

  function submitPsk(ssid, psk) {
    const n = networkFor(ssid);
    if (!n || psk.length === 0)
      return;
    clearError();
    promptSsid = "";
    n.connectWithPsk(psk);
  }

  function onFailed(ssid, reason) {
    const row = rowFor(ssid);
    const f = Model.failure(reason, row ? row.secured : true, reasons);
    showError(ssid, f.text);
    if (f.reprompt)
      promptSsid = ssid;
  }

  // ---- popup lifecycle ------------------------------------------------
  property bool scanWanted: false
  onPopupOpenChanged: {
    if (popupOpen) {
      rebuild();
      scanArm.restart();
    } else {
      scanArm.stop();
      scanWanted = false;
      promptSsid = "";
      clearError();
    }
  }

  Timer {
    id: errorTimer
    interval: 6000
    onTriggered: root.clearError()
  }
  // Defer the scan past the first frame; the D-Bus write is synchronous.
  Timer {
    id: scanArm
    interval: 80
    onTriggered: root.scanWanted = root.popupOpen
  }
  // Keep signal strengths fresh while open.
  Timer {
    interval: 3000
    repeat: true
    running: root.popupOpen
    onTriggered: root.rebuild()
  }

  Binding {
    target: root.wifiDevice
    property: "scannerEnabled"
    value: root.scanWanted
    when: root.wifiDevice !== null
  }

  // Failure signals come from the network objects themselves.
  Instantiator {
    model: root.wifiDevice ? root.wifiDevice.networks : null
    delegate: Connections {
      required property var modelData
      target: modelData
      function onConnectionFailed(reason) {
        root.onFailed(modelData.name, reason);
      }
    }
  }
}
