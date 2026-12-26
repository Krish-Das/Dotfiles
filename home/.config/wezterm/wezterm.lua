local wezterm = require("wezterm")
local c = wezterm.config_builder()

c.font = wezterm.font("JetBrainsMono Nerd Font")
c.font_size = 11
c.line_height = 1.0
c.harfbuzz_features = { "calt=0", "ss01=1", "zero" }
c.unicode_version = 14
c.adjust_window_size_when_changing_font_size = false

local schemes = {
  "Tokyo Night",
  "Catppuccin Mocha",
  "ChallengerDeep",
  "GitHub Dark",
}
c.color_scheme = schemes[2]
c.colors = {
  background = "black",
}
c.force_reverse_video_cursor = true

c.window_background_opacity = 1
c.window_decorations = "RESIZE"
c.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
c.hide_tab_bar_if_only_one_tab = true

c.cursor_thickness = 2
c.scrollback_lines = 10000
c.window_close_confirmation = "NeverPrompt"

c.max_fps = 120
c.animation_fps = 120

c.keys = {
  { key = "L", mods = "CTRL|SHIFT", action = wezterm.action.ShowLauncher },
}

return c
