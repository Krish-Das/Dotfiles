// busctl --json=short prints {"type":"b","data":true}, one line per battery.
function parseLimitEnabled(text) {
  const lines = String(text || "").split("\n")
  for (let i = 0; i < lines.length; i++) {
    try {
      if (JSON.parse(lines[i]).data === true) return true
    } catch (e) {}
  }
  return false
}

function percent(device) {
  if (!device || !device.isPresent) return -1
  return Math.round(Number(device.percentage || 0) * 100)
}

// Limit on, plugged in, not charging: the limit is holding the battery.
function isHolding(device, limitEnabled, states) {
  if (!limitEnabled || !device || !device.isPresent) return false
  return device.state !== states.Charging
    && device.state !== states.Discharging
    && device.state !== states.PendingDischarge
}

function iconName(level, flags) {
  if (flags.holding) return "battery_android_shield"
  if (flags.charging) return "battery_android_bolt"
  if (flags.critical) return "battery_android_alert"
  const step = Math.min(7, Math.floor(Math.max(0, level) / 12.5))
  return step === 7 ? "battery_android_full" : "battery_android_" + step
}

function toneName(flags) {
  if (flags.holding) return "success"
  if (flags.critical) return "danger"
  if (flags.low) return "caution"
  return "content"
}

if (typeof module !== "undefined") {
  module.exports = {
    parseLimitEnabled: parseLimitEnabled,
    percent: percent,
    isHolding: isHolding,
    iconName: iconName,
    toneName: toneName
  }
}
