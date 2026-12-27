# Hyprland Keybindings

Source: `hyprland.lua` and `layouts.lua`. `SUPER` is the main modifier
(Windows key). Change it in `constants.lua` or `constants_local.lua` (see
`README.md`).

## Applications and System

| Key                   | Action                                     |
| --------------------- | ------------------------------------------ |
| `SUPER + T`           | Open terminal                              |
| `SUPER + E`           | Open file manager                          |
| `SUPER + Space`       | Open app launcher                          |
| `SUPER + X`           | Close window                               |
| `SUPER + M`           | Exit Hyprland                              |
| `SUPER + V`           | Toggle cursor-clip clipboard manager       |
| `SUPER + Shift + V`   | Toggle clipboard launcher                  |
| `SUPER + Shift + P`   | Pick color and copy it                     |
| `SUPER + Alt + Space` | Switch keyboard layout (Dvorak and QWERTY) |

## Window Layout

| Key                 | Action                          |
| ------------------- | ------------------------------- |
| `SUPER + Ctrl + V`  | Toggle floating                 |
| `SUPER + P`         | Toggle pseudo-tiling (master)   |
| `SUPER + Shift + J` | Toggle split direction (master) |
| `SUPER + F`         | Fullscreen (hides bar)          |
| `SUPER + Shift + F` | Maximize (keeps bar)            |
| `ALT + Tab`         | Focus last window               |

`SUPER + P` and `SUPER + Shift + J` change in scrolling. See
[Scrolling Layout](#scrolling-layout).

## Focus and Move

These keys work in both layouts. In scrolling, some change. See
[Scrolling Layout](#scrolling-layout).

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

## Scrolling Layout

Set `layout` in `constants.lua` (or `constants_local.lua`) to `scrolling` or
`master`, then reload. Binds are defined in `layouts.lua`. Keys not listed
here are the same as in the master layout.

| Key                     | Action in scrolling                    |
| ----------------------- | -------------------------------------- |
| `SUPER + H`             | Focus column on the left               |
| `SUPER + L`             | Focus column on the right              |
| `SUPER + K`             | Focus window above, in the same column |
| `SUPER + J`             | Focus window below, in the same column |
| `SUPER + Shift + Left`  | Swap column with the one on the left   |
| `SUPER + Shift + Right` | Swap column with the one on the right  |
| `SUPER + Shift + Up`    | Move window up, in the same column     |
| `SUPER + Shift + Down`  | Move window down, in the same column   |
| `SUPER + Ctrl + Left`   | Move window to the previous column     |
| `SUPER + Ctrl + Right`  | Move window to the next column         |
| `SUPER + P`             | Fit active column                      |
| `SUPER + C`             | Center column                          |
| `SUPER + R`             | Cycle preset column widths             |
| `SUPER + =`             | Widen column by 10%                    |
| `SUPER + -`             | Narrow column by 10%                   |
| `SUPER + Shift + =`     | Next preset width                      |
| `SUPER + Shift + -`     | Previous preset width                  |

`SUPER + Shift + J` (toggle split) is not bound in scrolling.

## Window Groups (Tabs)

In scrolling, `SUPER + Ctrl + Left/Right` move the window between columns
instead. `SUPER + Ctrl + Up/Down` still join a group.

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
