local notify = require("utils.notify")
local wezterm = require("wezterm")

local M = {}

local registered = false
local is_periodic_save = false

local function state_name(file_path)
  local name = file_path:match("([^/]+)$") or file_path

  for _, suffix in ipairs({ ".age", ".rage", ".gpg", ".json" }) do
    if name:sub(-#suffix) == suffix then
      name = name:sub(1, -(#suffix + 1))
    end
  end

  return name
end

function M.setup()
  if registered then
    return
  end

  registered = true

  wezterm.on("resurrect.error", function(err)
    notify.error(nil, "WezTerm resurrect error", tostring(err))
  end)

  wezterm.on("resurrect.state_manager.periodic_save.start", function()
    is_periodic_save = true
  end)

  wezterm.on("resurrect.state_manager.periodic_save.finished", function()
    is_periodic_save = false
  end)

  wezterm.on("resurrect.file_io.write_state.finished", function(file_path, event_type)
    if event_type ~= "workspace" or is_periodic_save then
      return
    end

    notify.toast(nil, "WezTerm resurrect", "Saved workspace " .. state_name(file_path))
  end)

  wezterm.on("resurrect.state_manager.load_state.finished", function(name, state_type)
    notify.toast(nil, "WezTerm resurrect", string.format("Loaded %s %s", state_type, name))
  end)

  wezterm.on("resurrect.state_manager.delete_state.finished", function(file_path)
    notify.toast(nil, "WezTerm resurrect", "Deleted state " .. state_name(file_path))
  end)
end

return M
