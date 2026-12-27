# Hyprland config

The tracked config works on its own. Per-machine changes go in two optional
files in `~/.config/hypr/`. Git does not track them. Missing files are fine.

## constants_local.lua

Changes the values in `constants.lua`. Return a table with only the keys you
want to change. Other keys use the defaults.

```lua
return {
  terminal = "kitty",
}
```

| Key           | Default                   |
| ------------- | ------------------------- |
| `layout`      | `scrolling`               |
| `mainMod`     | `SUPER`                   |
| `terminal`    | `footclient -N \|\| foot` |
| `fileManager` | `nautilus`                |
| `menu`        | `fuzzel`                  |

Rule: this file only returns a table. Do not call `hl.*` in it. It loads
before the rest of the config, so the repo settings would overwrite it.

## overrides.lua

Free-form tweaks. `hyprland.lua` loads it last, so it wins over the repo
settings. Any `hl.config`, `hl.bind`, or `hl.window_rule` call works.

Do not set `general.layout` here. Use `constants_local.lua` for that.

## Templates

Copy a template from `examples/` and rename it. Stow ignores `*.example.lua`
files.

- [constants_local.example.lua](examples/constants_local.example.lua) to
  `~/.config/hypr/constants_local.lua`
- [overrides.example.lua](examples/overrides.example.lua) to
  `~/.config/hypr/overrides.lua`
