local palette = require("design.palette")

local M = {}

function M.setup(config)
  config.font_size = 13
  config.window_background_opacity = 0.75
  config.macos_window_background_blur = 20

  config.use_ime = true

  config.integrated_title_button_style = "MacOsNative"
  config.show_tabs_in_tab_bar = false
  config.show_new_tab_button_in_tab_bar = false

  config.use_fancy_tab_bar = false
  -- Make tab bar bg transparent
  config.colors = {
    tab_bar = {
      background = "none",
    },
  }

  config.window_frame = {
    border_left_width = "0cell",
    border_right_width = "0cell",
    border_bottom_height = "0cell",
    border_top_height = "0cell",
  }

  config.window_background_gradient = {
    colors = { palette.main.base },
  }

  config.window_padding = {
    left = "2cell",
    right = "2cell",
    top = "0.5cell",
    bottom = "0.5cell",
  }
end

return M
