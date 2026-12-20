# Hyprland Keybindings

Source: `hyprland.lua`. `SUPER` is the main modifier (Windows key).

## Applications and System

| Key                   | Action                                     |
| --------------------- | ------------------------------------------ |
| `SUPER + T`           | Open terminal                              |
| `SUPER + E`           | Open file manager                          |
| `SUPER + Space`       | Open app launcher                          |
| `SUPER + C`           | Close window                               |
| `SUPER + M`           | Exit Hyprland                              |
| `SUPER + V`           | Toggle cursor clip                         |
| `SUPER + Shift + V`   | Toggle clipboard launcher                  |
| `SUPER + Shift + P`   | Pick color and copy it                     |
| `SUPER + Alt + Space` | Switch keyboard layout (Dvorak and QWERTY) |

## Window Layout

| Key                 | Action                 |
| ------------------- | ---------------------- |
| `SUPER + Ctrl + V`  | Toggle floating        |
| `SUPER + P`         | Toggle pseudo-tiling   |
| `SUPER + Shift + J` | Toggle split direction |
| `SUPER + F`         | Fullscreen (hides bar) |
| `SUPER + Shift + F` | Maximize (keeps bar)   |
| `ALT + Tab`         | Focus last window      |

## Focus and Move

| Key                     | Action            |
| ----------------------- | ----------------- |
| `SUPER + H`             | Focus left        |
| `SUPER + J`             | Focus down        |
| `SUPER + K`             | Focus up          |
| `SUPER + L`             | Focus right       |
| `SUPER + Shift + Left`  | Move window left  |
| `SUPER + Shift + Right` | Move window right |
| `SUPER + Shift + Up`    | Move window up    |
| `SUPER + Shift + Down`  | Move window down  |
| `SUPER + Left mouse`    | Drag window       |
| `SUPER + Right mouse`   | Resize window     |

## Window Groups (Tabs)

| Key                    | Action                          |
| ---------------------- | ------------------------------- |
| `SUPER + G`            | Toggle group                    |
| `SUPER + Shift + G`    | Remove window from group        |
| `SUPER + Ctrl + Left`  | Move window into group on left  |
| `SUPER + Ctrl + Right` | Move window into group on right |
| `SUPER + Ctrl + Up`    | Move window into group above    |
| `SUPER + Ctrl + Down`  | Move window into group below    |
| `SUPER + [`            | Previous group tab              |
| `SUPER + ]`            | Next group tab                  |

## Workspaces

| Key                        | Action                          |
| -------------------------- | ------------------------------- |
| `SUPER + 1` to `SUPER + 9` | Switch to workspace 1 to 9      |
| `SUPER + 0`                | Switch to workspace 10          |
| `SUPER + Shift + 1` to `9` | Move window to workspace 1 to 9 |
| `SUPER + Shift + 0`        | Move window to workspace 10     |
| `SUPER + S`                | Toggle scratchpad (`magic`)     |
| `SUPER + Shift + S`        | Move window to scratchpad       |
| `SUPER + Scroll up`        | Previous workspace              |
| `SUPER + Scroll down`      | Next workspace                  |
| 3-finger horizontal swipe  | Switch workspace (touchpad)     |

## Media and Hardware

These keys work when the screen is locked.

| Key             | Action                           |
| --------------- | -------------------------------- |
| Volume Up       | Raise volume by 5% (repeats)     |
| Volume Down     | Lower volume by 5% (repeats)     |
| Volume Mute     | Toggle output mute (repeats)     |
| Mic Mute        | Toggle microphone mute (repeats) |
| Brightness Up   | Raise brightness by 5% (repeats) |
| Brightness Down | Lower brightness by 5% (repeats) |
| Next            | Next track (`playerctl`)         |
| Play/Pause      | Toggle playback (`playerctl`)    |
| Previous        | Previous track (`playerctl`)     |
