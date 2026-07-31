local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Color
config.color_scheme = "Everforest Dark (Gogh)"

-- Font
config.font_size = 16
config.line_height = 1.5
config.font = wezterm.font_with_fallback({
	"Monaspace Neon",
	"Noto Sans Mono CJK JP",
})

-- Appearance
config.enable_tab_bar = false
config.window_decorations = "RESIZE"
config.adjust_window_size_when_changing_font_size = false
config.window_padding = {
	left = "3cell",
	right = "4cell",
	top = "1cell",
	bottom = "0cell",
}

-- Scroll
config.alternate_buffer_wheel_scroll_speed = 0

return config
