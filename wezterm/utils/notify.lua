local wezterm = require("wezterm")

local M = {}

local DEFAULT_TIMEOUT_MS = 4000
local ERROR_TIMEOUT_MS = 10000

local function safe_gui_windows()
  if not wezterm.gui or not wezterm.gui.gui_windows then
    return nil
  end

  local ok, gui_windows = pcall(wezterm.gui.gui_windows)
  if not ok then
    return nil
  end

  return gui_windows
end

local function resolve_window(window)
  if window then
    return window
  end

  local gui_windows = safe_gui_windows()
  if not gui_windows or #gui_windows == 0 then
    return nil
  end

  return gui_windows[1]
end

local function toast(target, title, message, timeout_ms)
  if not target then
    return false
  end

  local ok = pcall(target.toast_notification, target, title, message, nil, timeout_ms)
  return ok
end

function M.toast(window, title, message, timeout_ms)
  local target = resolve_window(window)
  if toast(target, title, message, timeout_ms or DEFAULT_TIMEOUT_MS) then
    return
  end

  wezterm.log_info(title .. ": " .. message)
end

function M.error(window, title, message)
  local target = resolve_window(window)
  toast(target, title, message, ERROR_TIMEOUT_MS)

  wezterm.log_error(title .. ": " .. message)
end

return M
