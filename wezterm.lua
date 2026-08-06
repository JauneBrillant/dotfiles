local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Color
config.color_scheme = "rose-pine-dawn"

-- Font
config.font_size = 18
config.line_height = 1.5
config.font = wezterm.font_with_fallback({
	{ family = "Monaspace Neon", weight = "Medium" },
	"Noto Sans Mono CJK JP",
})

-- Appearance
config.window_decorations = "RESIZE"
config.adjust_window_size_when_changing_font_size = false
config.window_padding = {
	left = "2cell",
	right = "2cell",
	top = "0cell",
	bottom = "0cell",
}

-- Scroll
config.alternate_buffer_wheel_scroll_speed = 0

-- Tab indicator
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
config.tab_max_width = 0
config.show_new_tab_button_in_tab_bar = false
config.colors = {
	tab_bar = {
		background = "none",
	},
}
wezterm.on("update-status", function(window, _)
	local palette = window:effective_config().resolved_palette
	local brights = palette and palette.brights or {}
	local active_color = brights[3] or palette.foreground
	local inactive_color = brights[1] or palette.foreground

	local tabs = window:mux_window():tabs_with_info()
	local cells = {}
	for i, info in ipairs(tabs) do
		if i > 1 then
			table.insert(cells, { Text = " " })
		end
		if info.is_active then
			table.insert(cells, { Foreground = { Color = active_color } })
			table.insert(cells, { Text = "●" })
		else
			table.insert(cells, { Foreground = { Color = inactive_color } })
			table.insert(cells, { Text = "○" })
		end
	end
	table.insert(cells, { Text = " " })
	window:set_right_status(wezterm.format(cells))
end)

return config
