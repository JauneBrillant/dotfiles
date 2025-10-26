local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Color
config.color_scheme = "Everforest Dark (Gogh)"

-- Font
config.font_size = 16
config.line_height = 1.3
config.font = wezterm.font_with_fallback({
  "Monaspace Neon",
  "Noto Sans Mono CJK JP",
})

-- Appearance
config.enable_tab_bar = false
config.window_decorations = "RESIZE"
--config.window_padding = { left = 0, right = 10, top = 30, bottom = 0 }

return config
