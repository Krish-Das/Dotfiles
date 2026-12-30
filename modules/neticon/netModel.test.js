const assert = require("assert");
const { ICON, BARS, signalIcon, netView } = require("./NetModel.js");

const base = {
  wired: false,
  strength: null,
  connecting: false,
  limited: false,
  wifiEnabled: true,
};
const view = (o) => netView(Object.assign({}, base, o));
const eq = (o, icon, tone) =>
  assert.deepStrictEqual(view(o), { icon: icon, tone: tone });

eq({}, ICON.idle, "dim");
eq({ wifiEnabled: false }, ICON.off, "dim");
eq({ connecting: true }, ICON.connecting, "caution");
eq({ strength: 0 }, BARS[0], "ok");
eq({ strength: 1, connecting: true }, BARS[4], "ok");
eq({ strength: 0.5, limited: true }, ICON.warning, "caution");
eq({ wired: true, strength: 0.5, wifiEnabled: false }, ICON.wired, "ok");
eq({ wired: true, limited: true }, ICON.warning, "caution");
eq({ limited: true }, ICON.idle, "dim");
assert.deepStrictEqual([0.19, 0.2, 0.4, 0.6, 0.8].map(signalIcon), [
  BARS[0],
  BARS[1],
  BARS[2],
  BARS[3],
  BARS[4],
]);
console.log("ok");
