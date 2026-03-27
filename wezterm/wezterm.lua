local appearance = require("appearance")
local keybindings = require("action.keybindings")
local status_line = require("status_line")
local wezterm = require("wezterm")
local config = wezterm.config_builder()

appearance.setup(config)
keybindings.setup(config)
status_line.setup(config)

return config
