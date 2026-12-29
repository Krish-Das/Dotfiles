local wezterm = require("wezterm")
local c = wezterm.config_builder()

-- Shell ----------------------------------------------------------------------
-- Uses your login shell by default. To override, e.g. with fish:
-- c.default_prog = { "fish", "--interactive" }

-- Fonts ----------------------------------------------------------------------
c.font = wezterm.font("JetBrainsMono Nerd Font")
c.font_size = 11
c.line_height = 1.0
c.harfbuzz_features = { "calt=0", "ss01=1", "zero" }
c.unicode_version = 14
c.adjust_window_size_when_changing_font_size = false

-- Subpixel rendering (disabled). Uncomment all three to enable.
-- c.freetype_load_target = "HorizontalLcd" -- or "Light"
-- c.freetype_render_target = "HorizontalLcd"
-- c.freetype_load_flags = "NO_HINTING|NO_AUTOHINT"

-- Colors ---------------------------------------------------------------------
local schemes = {
  "Tokyo Night",
  "Catppuccin Mocha",
  "ChallengerDeep",
  "GitHub Dark",
}
c.color_scheme = schemes[2] -- Lua arrays start at 1
c.colors = {
  background = "black", -- overrides the scheme's background
  -- cursor_bg = "#DC322F",
  -- cursor_fg = "#fedad5",
}
c.force_reverse_video_cursor = true -- cursor swaps the cell's fg and bg colors

-- Window ---------------------------------------------------------------------
c.window_background_opacity = 1
c.window_decorations = "RESIZE"
c.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
c.hide_tab_bar_if_only_one_tab = true

-- Behavior -------------------------------------------------------------------
c.cursor_thickness = 2
c.scrollback_lines = 10000
c.window_close_confirmation = "NeverPrompt"

-- Performance ----------------------------------------------------------------
c.max_fps = 120
c.animation_fps = 120

-- Keys -----------------------------------------------------------------------
c.keys = {
  -- Replaces the default debug overlay shortcut
  { key = "L", mods = "CTRL|SHIFT", action = wezterm.action.ShowLauncher },
}

-- Load local, machine-specific overrides without erroring if missing.
-- Put your own tweaks in ~/.config/wezterm/overrides.lua (not tracked by git).
-- The file must return a function that receives the config builder.
local ok, overrides = pcall(require, "overrides")
if ok and type(overrides) == "function" then
  overrides(c)
end

return c
