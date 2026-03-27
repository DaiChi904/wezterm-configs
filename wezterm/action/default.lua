local wezterm = require("wezterm")

local M = {}

local function append_key(config, key)
  table.insert(config.keys, key)
end

function M.setup(config)
  append_key(config, {
    key = "c",
    mods = "CMD",
    action = wezterm.action.CopyTo("Clipboard"),
  })

  append_key(config, {
    key = "v",
    mods = "CMD",
    action = wezterm.action.PasteFrom("Clipboard"),
  })

  append_key(config, {
    key = "f",
    mods = "CMD",
    action = wezterm.action.Search("CurrentSelectionOrEmptyString"),
  })

  append_key(config, {
    key = "q",
    mods = "CMD",
    action = wezterm.action.QuitApplication,
  })

  append_key(config, {
    key = "n",
    mods = "CMD",
    action = wezterm.action.SpawnWindow,
  })

  append_key(config, {
    key = "t",
    mods = "CMD",
    action = wezterm.action.SpawnTab("CurrentPaneDomain"),
  })

  append_key(config, {
    key = "=",
    mods = "CMD",
    action = wezterm.action.IncreaseFontSize,
  })

  append_key(config, {
    key = "-",
    mods = "CMD",
    action = wezterm.action.DecreaseFontSize,
  })

  append_key(config, {
    key = "0",
    mods = "CMD",
    action = wezterm.action.ResetFontSize,
  })

  append_key(config, {
    key = "p",
    mods = "CMD|SHIFT",
    action = wezterm.action.ActivateCommandPalette,
  })

  append_key(config, {
    key = "r",
    mods = "CMD|CTRL",
    action = wezterm.action.ReloadConfiguration,
  })

  append_key(config, {
    key = "l",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ShowDebugOverlay,
  })

  append_key(config, {
    key = "LeftArrow",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ActivatePaneDirection("Left"),
  })

  append_key(config, {
    key = "RightArrow",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ActivatePaneDirection("Right"),
  })

  append_key(config, {
    key = "UpArrow",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ActivatePaneDirection("Up"),
  })

  append_key(config, {
    key = "DownArrow",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ActivatePaneDirection("Down"),
  })

  append_key(config, {
    key = "LeftArrow",
    mods = "CTRL|SHIFT|ALT",
    action = wezterm.action.AdjustPaneSize({ "Left", 1 }),
  })

  append_key(config, {
    key = "RightArrow",
    mods = "CTRL|SHIFT|ALT",
    action = wezterm.action.AdjustPaneSize({ "Right", 1 }),
  })

  append_key(config, {
    key = "UpArrow",
    mods = "CTRL|SHIFT|ALT",
    action = wezterm.action.AdjustPaneSize({ "Up", 1 }),
  })

  append_key(config, {
    key = "DownArrow",
    mods = "CTRL|SHIFT|ALT",
    action = wezterm.action.AdjustPaneSize({ "Down", 1 }),
  })

  append_key(config, {
    key = "z",
    mods = "CTRL|SHIFT",
    action = wezterm.action.TogglePaneZoomState,
  })

  append_key(config, {
    key = "Space",
    mods = "CTRL|SHIFT",
    action = wezterm.action.QuickSelect,
  })
end

return M
