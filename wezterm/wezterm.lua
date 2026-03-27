local appearance = require("appearance")
local status_line = require("status_line")
local wezterm = require("wezterm")
local config = wezterm.config_builder()

appearance.setup(config)
status_line.setup(config)

return config
