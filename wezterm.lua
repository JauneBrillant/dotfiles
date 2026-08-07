local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Color
config.color_scheme = "Everforest Dark (Gogh)"

-- Font
config.font_size = 14
config.line_height = 1.7
config.font = wezterm.font_with_fallback({
    { family = "Monaspace Neon" },
    "Noto Sans Mono CJK JP",
})

-- Appearance
config.window_decorations = "RESIZE"
config.adjust_window_size_when_changing_font_size = false
config.window_padding = {
    left = "2cell",
    right = "2cell",
}

-- Scroll
config.alternate_buffer_wheel_scroll_speed = 0

-- Tab indicator
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.tab_max_width = 0
config.show_new_tab_button_in_tab_bar = false
config.colors = {
    tab_bar = {
        background = "none",
        active_tab = { bg_color = "#343f44", fg_color = "#d3c6aa" },
        inactive_tab = { bg_color = "#2d353b", fg_color = "#859289" },
        inactive_tab_hover = { bg_color = "#343f44", fg_color = "#d3c6aa" },
    },
}
wezterm.on("update-status", function(window, _)
    local palette = window:effective_config().resolved_palette
    local active_fg = palette.foreground
    local inactive_fg = tostring(wezterm.color.parse(active_fg):desaturate(0.5):darken(0.3))
    local separator_fg = (palette.brights or {})[1] or inactive_fg

    local cells = {}
    for _, info in ipairs(window:mux_window():tabs_with_info()) do
        if #cells > 0 then
            table.insert(cells, { Foreground = { Color = separator_fg } })
            table.insert(cells, { Text = " │ " })
        end

        local title = info.tab:get_title()
        if title == nil or #title == 0 then
            title = info.tab:active_pane():get_title()
        end

        table.insert(cells, { Foreground = { Color = info.is_active and active_fg or inactive_fg } })
        table.insert(cells, { Text = string.format("%02d %s", info.index + 1, wezterm.truncate_right(title, 12)) })
    end
    table.insert(cells, { Text = " " })
    window:set_right_status(wezterm.format(cells))
end)

return config
