local wezterm = require("wezterm")

local M = {}

local plugin_url = "https://github.com/MLFlexer/resurrect.wezterm"
local resurrect = nil
local initialized = false
local logged_plugin_error = false
local startup_registered = false

M.encryption = {
  enable = false,
  method = "age",
  private_key = wezterm.home_dir .. "/.config/age/wezterm-resurrect.txt",
  public_key = "",
}

M.periodic_save = {
  interval_seconds = 300,
  save_tabs = false,
  save_windows = false,
  save_workspaces = true,
}

M.max_nlines = 5000

local function log_plugin_error_once(err)
  if logged_plugin_error then
    return
  end

  logged_plugin_error = true
  wezterm.log_error("failed to load resurrect.wezterm: " .. tostring(err))
end

local function load_plugin()
  if resurrect then
    return resurrect
  end

  local ok, plugin_or_err = pcall(wezterm.plugin.require, plugin_url)
  if not ok then
    log_plugin_error_once(plugin_or_err)
    return nil
  end

  resurrect = plugin_or_err
  return resurrect
end

local function safe_gui_windows()
  if not wezterm.gui or not wezterm.gui.gui_windows then
    return nil
  end

  -- Config evaluation can happen off the GUI thread during reloads.
  local ok, gui_windows = pcall(wezterm.gui.gui_windows)
  if not ok then
    return nil
  end

  return gui_windows
end

function M.setup()
  local plugin = load_plugin()
  if not plugin then
    return nil
  end

  if initialized then
    return plugin
  end

  initialized = true

  if M.encryption.enable then
    if M.encryption.public_key == "" then
      wezterm.log_error("resurrect encryption is enabled but public_key is empty")
    else
      plugin.state_manager.set_encryption(M.encryption)
    end
  end

  plugin.state_manager.periodic_save(M.periodic_save)
  plugin.state_manager.set_max_nlines(M.max_nlines)
  require("resurrect.events").setup()

  return plugin
end

function M.setup_on_gui_startup()
  if startup_registered then
    return
  end

  startup_registered = true

  wezterm.on("gui-startup", function()
    M.setup()
  end)
end

function M.bootstrap()
  M.setup_on_gui_startup()

  local gui_windows = safe_gui_windows()
  if gui_windows and #gui_windows > 0 then
    M.setup()
  end
end

return M
