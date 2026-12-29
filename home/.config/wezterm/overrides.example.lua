-- Local, machine-specific overrides.
-- Copy this file to ~/.config/wezterm/overrides.lua (not tracked by git).
-- Return a function that receives and modifies the main config builder.

local wezterm = require("wezterm")

return function(c)
  -- Example: use a different font
  -- c.font = wezterm.font("UbuntuMono Nerd Font")

  -- Example: adjust window opacity
  -- c.window_background_opacity = 0.9

  -- Example: add a custom key binding
  -- c.keys = c.keys or {}
  -- table.insert(c.keys, {
  --   key = "Enter",
  --   mods = "SHIFT",
  --   action = wezterm.action.SendString("\r"),
  -- })
end
