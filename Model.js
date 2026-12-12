// Pure logic for Net. No QML types, so it runs under node (model.test.js).
// Enum values owned by QML are passed in.

// Material Symbols ligature names.
const ICON = {
  off: "signal_wifi_off",
  idle: "signal_wifi_0_bar",
  s1: "network_wifi_1_bar",
  s2: "network_wifi_2_bar",
  s3: "network_wifi_3_bar",
  s4: "network_wifi",
  s5: "signal_wifi_4_bar",
  lock: "network_wifi_locked",
  check: "check",
  close: "signal_wifi_bad"
}

// strength is 0..1 (WifiNetwork.signalStrength).
function signalIcon(strength) {
  const s = strength || 0

  if (s >= 0.8) return ICON.s5
  if (s >= 0.6) return ICON.s4
  if (s >= 0.4) return ICON.s3
  if (s >= 0.2) return ICON.s2

  return ICON.s1
}

// Bar icon: radio off, connected (by strength), or enabled but idle.
function barIcon(wifiEnabled, connectedStrength) {
  if (!wifiEnabled) return ICON.off
  if (connectedStrength === null || connectedStrength === undefined) return ICON.idle
  return signalIcon(connectedStrength)
}

// Plain-object rows. `sec` carries the WifiSecurityType values. While a
// password is typed (`frozen`), signal and order are held so a scan can't
// rebuild the delegates and steal focus from the field.
function buildRows(nets, prev, frozen, sec) {
  const held = Object.create(null)
  if (frozen) for (let j = 0; j < prev.length; j++) held[prev[j].ssid] = prev[j]

  const next = []
  for (let i = 0; i < nets.length; i++) {
    const n = nets[i]
    if (!n || !n.name) continue
    const s = n.security
    next.push({
      ssid: n.name,
      connected: !!n.connected,
      known: !!n.known,
      busy: !!n.stateChanging,
      signal: frozen && n.name in held ? held[n.name].signal : Math.round((n.signalStrength || 0) * 100) / 100,
      secured: s !== sec.Open && s !== sec.Owe,
      enterprise: s === sec.Wpa2Eap || s === sec.WpaEap
    })
  }
  next.sort(function(a, b) {
    if (frozen) {
      const ha = a.ssid in held, hb = b.ssid in held
      if (ha && hb) return prev.indexOf(held[a.ssid]) - prev.indexOf(held[b.ssid])
      if (ha !== hb) return ha ? -1 : 1
    }
    if (a.connected !== b.connected) return a.connected ? -1 : 1
    if (a.known !== b.known) return a.known ? -1 : 1
    return b.signal - a.signal
  })
  return next
}

// Cheap change detector over live objects.
function stateKey(nets) {
  const k = []
  for (let i = 0; i < nets.length; i++) {
    const n = nets[i]
    if (n) k.push([n.name, n.connected, n.known, n.stateChanging].join("|"))
  }
  return k.sort().join(";")
}

// A connect in flight: changing state on a network that isn't connected yet.
function connecting(nets) {
  for (let i = 0; i < nets.length; i++)
    if (nets[i] && nets[i].stateChanging && !nets[i].connected) return true
  return false
}

// Failure -> message, and whether to reopen the password field.
// `r` carries the ConnectionFailReason values.
function failure(reason, secured, r) {
  if (secured && reason === r.NoSecrets) return { text: "Password required", reprompt: true }
  if (secured && reason === r.WifiAuthTimeout) return { text: "Wrong password", reprompt: true }
  if (reason === r.WifiNetworkLost) return { text: "Network lost", reprompt: false }
  return { text: "Failed to connect", reprompt: false }
}

// "disconnect" | "connect" | "prompt" | "enterprise"
function clickAction(row) {
  if (row.connected) return "disconnect"
  if (row.secured && !row.known) return row.enterprise ? "enterprise" : "prompt"
  return "connect"
}

if (typeof module !== "undefined") {
  module.exports = { ICON: ICON, signalIcon: signalIcon, barIcon: barIcon, buildRows: buildRows,
    stateKey: stateKey, connecting: connecting, failure: failure, clickAction: clickAction }
}
