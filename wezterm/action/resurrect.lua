local resurrect_config = require("resurrect.config")
local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

local function append_key(config, key)
  table.insert(config.keys, key)
end

local function with_resurrect(callback)
  return wezterm.action_callback(function(window, pane)
    local resurrect = resurrect_config.setup()
    if not resurrect then
      return
    end

    callback(resurrect, window, pane)
  end)
end

local function normalize_state_name(raw_name)
  local name = raw_name:match("([^/]+)$") or raw_name

  for _, suffix in ipairs({ ".age", ".rage", ".gpg", ".json" }) do
    if name:sub(-#suffix) == suffix then
      name = name:sub(1, -(#suffix + 1))
    end
  end

  return name
end

local function restore_workspace_into_window(resurrect, mux_window, state)
  resurrect.workspace_state.restore_workspace(state, {
    close_open_tabs = true,
    window = mux_window,
    relative = true,
    restore_text = true,
    on_pane_restore = resurrect.tab_state.default_on_pane_restore,
  })
end

local function safe_restore_workspace_into_window(resurrect, mux_window, state)
  local workspace = state.workspace or "<unknown>"
  local window_count = state.window_states and #state.window_states or 0
  wezterm.log_info(
    string.format("restoring workspace '%s' with %d saved window(s)", workspace, window_count)
  )

  local ok_restore, err = pcall(restore_workspace_into_window, resurrect, mux_window, state)
  if not ok_restore then
    wezterm.log_error("failed to restore workspace state: " .. tostring(err))
  end
end

local function workspace_state_names(resurrect)
  local state_dir = resurrect.state_manager.save_state_dir .. "workspace"
  local handle = io.popen('find "' .. state_dir .. '" -maxdepth 1 -type f -name "*.json"')
  if not handle then
    return {}
  end

  local names = {}
  for line in handle:lines() do
    local name = normalize_state_name(line)
    if name then
      table.insert(names, name)
    end
  end
  handle:close()

  table.sort(names)
  return names
end

local function workspace_state_choice_label(name, active_workspace)
  local is_active = name == active_workspace
  return wezterm.format({
    { Background = { Color = is_active and "#ae8b2d" or "#5c6d74" } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = is_active and " ACTIVE " or " SAVED  " },
    { Background = { Color = "#3e3f46" } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = " " .. name .. " " },
  })
end

local function choose_workspace_state(resurrect, window, pane, title, description, callback)
  local choices = {}
  for _, name in ipairs(workspace_state_names(resurrect)) do
    table.insert(choices, {
      id = name,
      label = workspace_state_choice_label(name, window:active_workspace()),
    })
  end

  if #choices == 0 then
    wezterm.log_info("no saved workspace states were found")
    return
  end

  window:perform_action(
    act.InputSelector({
      title = title,
      choices = choices,
      fuzzy = true,
      fuzzy_description = description,
      action = wezterm.action_callback(function(_, _, id)
        if not id then
          return
        end

        callback(id)
      end),
    }),
    pane
  )
end

local function restore_workspace_state(resurrect, window, _pane, state_name)
  local state = resurrect.state_manager.load_state(state_name, "workspace")
  if not state or next(state) == nil then
    return
  end

  local workspace = state.workspace or state_name
  local mux_window = window:mux_window()
  if not mux_window then
    wezterm.log_error("failed to resolve current mux window for workspace restore")
    return
  end

  if mux_window:get_workspace() ~= workspace then
    wezterm.log_info("moving current window to workspace '" .. workspace .. "'")
    local ok_set_workspace, err = pcall(function()
      mux_window:set_workspace(workspace)
    end)
    if not ok_set_workspace then
      wezterm.log_error("failed to move current window to workspace: " .. tostring(err))
      return
    end

    pcall(function()
      wezterm.mux.set_active_workspace(workspace)
    end)
  end

  safe_restore_workspace_into_window(resurrect, mux_window, state)
end

local function prompt_delete_state(resurrect, window, pane)
  choose_workspace_state(
    resurrect,
    window,
    pane,
    "Delete Workspace State",
    "Select a saved workspace to delete.",
    function(state_name)
      resurrect.state_manager.delete_state("/workspace/" .. state_name .. ".json")
    end
  )
end

function M.setup(config)
  append_key(config, {
    key = "s",
    mods = "CTRL|CMD",
    action = with_resurrect(function(resurrect)
      resurrect.state_manager.save_state(resurrect.workspace_state.get_workspace_state())
    end),
  })

  append_key(config, {
    key = "l",
    mods = "CTRL|CMD",
    action = with_resurrect(function(resurrect, window, pane)
      choose_workspace_state(
        resurrect,
        window,
        pane,
        "Load Workspace",
        "Select a saved workspace to load.",
        function(state_name)
          restore_workspace_state(resurrect, window, pane, state_name)
        end
      )
    end),
  })

  append_key(config, {
    key = "d",
    mods = "CTRL|CMD",
    action = with_resurrect(function(resurrect, window, pane)
      prompt_delete_state(resurrect, window, pane)
    end),
  })

  -- macOS reserves CTRL+CMD+d for dictionary lookup in many apps, so keep a fallback.
  append_key(config, {
    key = "x",
    mods = "CTRL|CMD",
    action = with_resurrect(function(resurrect, window, pane)
      prompt_delete_state(resurrect, window, pane)
    end),
  })
end

return M
