local appearance = require("appearance")
local keybindings = require("action.keybindings")
local resurrect = require("resurrect.config")
local status_line = require("status_line")
local wezterm = require("wezterm")
local config = wezterm.config_builder()

appearance.setup(config)
resurrect.bootstrap()
keybindings.setup(config)
status_line.setup(config)

return config
