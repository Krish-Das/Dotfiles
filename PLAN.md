The plan is locked. Everything below is final, with your override applied to labels.

## Final spec

**Labels**

| Module | Icon | Text |
|---|---|---|
| Audio | volume level or muted | percentage |
| Battery | level or charging | percentage |
| Network | wifi strength, wired, or off | SSID (nothing when wired or offline) |
| Bluetooth | on, off, or connected | connected-device count when above 0 |
| Clock | none | `Sat 12 Dec  14:05` (24h) |

**State rules**

| Module | Rule |
|---|---|
| Audio | muted → `danger`; volume above 100% → `caution`; else `content` |
| Battery | charging → `accent`; ≤10% → `danger`; ≤20% → `caution`; else `content` |
| Network | connected → `content`; connecting → `caution`; disconnected or wifi off → `subdued`; connectivity check ignored |
| Bluetooth | adapter off → `subdued`; a device connected → `accent`; else `content` |
| Workspaces | focused → `accent`; occupied → `content`; empty → `subdued` |

**Carried over from earlier**
- **Tokens:** `surface, content, subdued, accent, caution, danger`, with opacity as one `Theme` value.
- **Primitives:** `Icon { name }`, `Label { text }`, `Module`, `Popup` (shared base, one open at a time), `Slider`. Each owns its rendering in one place.
- **Services:** `Audio, Net, Bt, Power, Tray, Hypr`, holding all logic and raw Material ligature names.
- **Layout:** workspaces 1–5 per monitor | clock | tray, network, bluetooth, audio, battery on every bar.
- **Interactions:** audio click opens the popup, middle-click mutes, scroll ±5%. Network and bluetooth spawn `nmtui` / `bluetui` in `kitty`. Tray left-click activates and right-click opens the app's menu.
- **Placement:** `~/.config/quickshell/`, started with `exec-once = quickshell`.
- **Out of scope:** tooltips, config files, theming, brightness, power menu, launcher.

## Open items before implementation
These are facts to verify, not decisions:
1. The scale of UPower `percentage`. Existing configs treat it as 0–1.
2. The exact Pipewire (default sink, volume, mute tracking) and SystemTray (activate, menu) API shapes in 0.3.x.
3. The `ttf-material-symbols-variable` package name and whether the fill and weight axes are reachable via `font.variableAxes`.
