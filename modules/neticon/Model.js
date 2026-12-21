// Pure logic for Net. No QML types, so it runs under node (model.test.js).

// Material Symbols ligature names.
const ICON = {
  off: "signal_wifi_off",
  idle: "signal_wifi_0_bar",
  connecting: "wifi_find",
  warning: "signal_wifi_bad",
  wired: "lan",
};

// Weakest to strongest, 20% of signal per step.
const BARS = [
  "network_wifi_1_bar",
  "network_wifi_2_bar",
  "network_wifi_3_bar",
  "network_wifi",
  "signal_wifi_4_bar",
];

// strength is 0..1
function signalIcon(strength) {
  const step = Math.floor((strength || 0) * 5);
  return BARS[Math.max(0, Math.min(BARS.length - 1, step))];
}

// s: { wired, strength, connecting, limited, wifiEnabled }
// strength is null when Wi-Fi isn't connected.
// A working link wins over a connect in progress, and wired wins over Wi-Fi.
// tone: "ok" healthy, "dim" off or idle, "caution" needs attention.
function netView(s) {
  const wifi = s.strength !== null && s.strength !== undefined;
  if (s.wired || wifi) {
    if (s.limited) return { icon: ICON.warning, tone: "caution" };
    return { icon: s.wired ? ICON.wired : signalIcon(s.strength), tone: "ok" };
  }
  if (s.connecting) return { icon: ICON.connecting, tone: "caution" };
  return s.wifiEnabled
    ? { icon: ICON.idle, tone: "dim" }
    : { icon: ICON.off, tone: "dim" };
}

if (typeof module !== "undefined") {
  module.exports = {
    ICON: ICON,
    BARS: BARS,
    signalIcon: signalIcon,
    netView: netView,
  };
}
