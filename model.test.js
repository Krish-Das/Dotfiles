const assert = require("assert")
const M = require("./Model.js")
const sec = { Open: 10, Owe: 9, Wpa2Eap: 2, WpaEap: 4, Wpa2Psk: 6 }
const r = { NoSecrets: 1, WifiAuthTimeout: 4, WifiNetworkLost: 5 }
const n = (name, o) => Object.assign({ name, connected: false, known: false, stateChanging: false, signalStrength: 0.5, security: sec.Wpa2Psk }, o)

// icons are ligature names (letters/digits/underscore)
for (const v of Object.values(M.ICON)) assert.match(v, /^[a-z0-9_]+$/)
assert.strictEqual(M.signalIcon(0.8), "network_wifi")
assert.strictEqual(M.signalIcon(0.75), "network_wifi")
assert.strictEqual(M.signalIcon(0.5), "network_wifi_3_bar")
assert.strictEqual(M.signalIcon(0.25), "network_wifi_2_bar")
assert.strictEqual(M.signalIcon(0.1), "network_wifi_1_bar")
assert.strictEqual(M.signalIcon(undefined), "network_wifi_1_bar")
assert.strictEqual(M.barIcon(false, 0.9), "wifi_off")
assert.strictEqual(M.barIcon(true, null), "signal_wifi_0_bar")
assert.strictEqual(M.barIcon(true, 0.9), "network_wifi")

// ordering: connected, known, then signal
const nets = [n("weak", { signalStrength: 0.2 }), n("strong", { signalStrength: 0.9 }),
  n("saved", { known: true, signalStrength: 0.3 }), n("on", { connected: true, known: true, signalStrength: 0.1 }),
  null, n("")]
const rows = M.buildRows(nets, [], false, sec)
assert.deepStrictEqual(rows.map(x => x.ssid), ["on", "saved", "strong", "weak"])
assert.strictEqual(rows[2].secured, true)
assert.strictEqual(M.buildRows([n("o", { security: sec.Open }), n("e", { security: sec.Owe })], [], false, sec).every(x => !x.secured), true)
assert.strictEqual(M.buildRows([n("x", { security: sec.Wpa2Eap })], [], false, sec)[0].enterprise, true)

// frozen: signal and order held while typing; new networks sort after
const shuffled = [n("weak", { signalStrength: 0.99 }), n("strong", { signalStrength: 0.01 }),
  n("saved", { known: true }), n("on", { connected: true, known: true }), n("fresh", { signalStrength: 1 })]
const frozen = M.buildRows(shuffled, rows, true, sec)
assert.deepStrictEqual(frozen.map(x => x.ssid), ["on", "saved", "strong", "weak", "fresh"])
assert.strictEqual(frozen.find(x => x.ssid === "weak").signal, 0.2)

// stateKey stable under reordering, changes with state
assert.strictEqual(M.stateKey([n("a"), n("b")]), M.stateKey([n("b"), n("a")]))
assert.notStrictEqual(M.stateKey([n("a"), n("b")]), M.stateKey([n("a", { connected: true }), n("b")]))

// connecting: in flight on a network that is not yet connected
assert.strictEqual(M.connecting([n("a"), n("b", { stateChanging: true })]), true)
assert.strictEqual(M.connecting([n("a", { stateChanging: true, connected: true })]), false)
assert.strictEqual(M.connecting([null, n("a")]), false)

// failures
assert.deepStrictEqual(M.failure(1, true, r), { text: "Password required", reprompt: true })
assert.deepStrictEqual(M.failure(4, true, r), { text: "Wrong password", reprompt: true })
assert.deepStrictEqual(M.failure(1, false, r), { text: "Failed to connect", reprompt: false })
assert.deepStrictEqual(M.failure(4, false, r), { text: "Failed to connect", reprompt: false })
assert.deepStrictEqual(M.failure(5, true, r), { text: "Network lost", reprompt: false })

// click decisions
const row = (o) => Object.assign({ connected: false, known: false, secured: true, enterprise: false }, o)
assert.strictEqual(M.clickAction(row({ connected: true })), "disconnect")
assert.strictEqual(M.clickAction(row({ known: true })), "connect")
assert.strictEqual(M.clickAction(row({ secured: false })), "connect")
assert.strictEqual(M.clickAction(row({})), "prompt")
assert.strictEqual(M.clickAction(row({ enterprise: true })), "enterprise")
console.log("model tests pass")
