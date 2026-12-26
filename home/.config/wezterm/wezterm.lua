local wezterm = require("wezterm")
local c = {}

if wezterm.config_builder then
	c = wezterm.config_builder()
end

c.font = wezterm.font_with_fallback({
	{ family = "TX-02" },
	{ family = "JetBrainsMono Nerd Font" },
})
c.color_scheme = "Catppuccin Mocha"

c.window_decorations = "NONE"
c.hide_tab_bar_if_only_one_tab = true
c.window_padding = {
	left = 0,
	right = 0,
	top = 0,
	bottom = 0,
}

c.max_fps = 120
c.animation_fps = 120

return c
