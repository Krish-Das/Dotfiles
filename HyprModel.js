function workspaceRows(workspaces, monitorName, maxId) {
  const rows = []
  for (let i = 0; i < workspaces.length; i++) {
    const w = workspaces[i]
    if (!w || !w.monitor || w.monitor.name !== monitorName) continue
    if (w.id < 1 || w.id > maxId) continue
    const windows = w.toplevels ? w.toplevels.values.length : 0
    const urgent = !!w.urgent
    if (windows === 0 && !w.active && !urgent) continue
    const row = { id: w.id, active: !!w.active, urgent: urgent, windows: windows }
    row.tone = toneName(row)
    row.toneWeight = toneWeight(row)
    rows.push(row)
  }
  rows.sort(function (a, b) { return a.id - b.id })
  return rows
}

function toneName(row) {
  if (row.active) return "blue1"
  if (row.urgent) return "red1"
  if (row.windows > 0) return "dark1"
  return "dark3"
}

function toneWeight(row) {
  return row.active || row.urgent ? 800 : 400
}
