local cwd_utils = require("utils.cwd")
local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

local function append_key(config, key)
  table.insert(config.keys, key)
end

local function resolve_action_pane(window, pane)
  local ok, active_pane = pcall(function()
    return window:active_pane()
  end)
  if ok and active_pane then
    return active_pane
  end

  return pane
end

local function safe_cwd(pane)
  local ok, cwd = pcall(cwd_utils.get_cwd, pane)
  if ok and cwd ~= "" then
    return cwd
  end
end

local function workspace_names()
  local names = wezterm.mux.get_workspace_names()
  table.sort(names)
  return names
end

local function workspace_choice_label(name, is_active)
  local bg = is_active and "#ae8b2d" or "#5c6d74"
  return wezterm.format({
    { Background = { Color = bg } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = is_active and " ACTIVE " or "      " },
    { Background = { Color = "#3e3f46" } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = " " .. name .. " " },
  })
end

local function confirm_choice_label(kind, text, bg)
  return wezterm.format({
    { Background = { Color = bg } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = " " .. kind .. " " },
    { Background = { Color = "#3e3f46" } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = " " .. text .. " " },
  })
end

local function current_workspace(window)
  return window:active_workspace()
end

local function choose_workspace(window, pane)
  local active = current_workspace(window)
  local choices = {}

  for _, name in ipairs(workspace_names()) do
    table.insert(choices, {
      id = name,
      label = workspace_choice_label(name, name == active),
    })
  end

  window:perform_action(
    act.InputSelector({
      title = "Workspaces",
      choices = choices,
      fuzzy = true,
      fuzzy_description = "Select a workspace.",
      action = wezterm.action_callback(function(inner_window, inner_pane, id)
        if not id then
          return
        end

        inner_window:perform_action(act.SwitchToWorkspace({ name = id }), resolve_action_pane(inner_window, inner_pane))
      end),
    }),
    pane
  )
end

local function prompt_new_workspace(window, pane)
  window:perform_action(
    act.PromptInputLine({
      description = "New workspace name",
      action = wezterm.action_callback(function(inner_window, inner_pane, line)
        if not line or line == "" then
          return
        end

        local target_pane = resolve_action_pane(inner_window, inner_pane)
        inner_window:perform_action(
          act.SwitchToWorkspace({
            name = line,
            spawn = {
              cwd = safe_cwd(target_pane),
            },
          }),
          target_pane
        )
      end),
    }),
    pane
  )
end

local function prompt_rename_workspace(window, pane)
  local workspace = current_workspace(window)

  window:perform_action(
    act.PromptInputLine({
      description = "Rename workspace: " .. workspace,
      action = wezterm.action_callback(function(_, _, line)
        if not line or line == "" then
          return
        end

        wezterm.mux.rename_workspace(workspace, line)
      end),
    }),
    pane
  )
end

local function workspace_windows(workspace)
  local windows = {}

  for _, mux_window in ipairs(wezterm.mux.all_windows()) do
    if mux_window:get_workspace() == workspace then
      table.insert(windows, mux_window)
    end
  end

  return windows
end

local function workspace_tab_targets(workspace)
  local targets = {}

  for _, mux_window in ipairs(workspace_windows(workspace)) do
    local gui_window = mux_window:gui_window()
    if gui_window then
      for _, tab in ipairs(mux_window:tabs()) do
        table.insert(targets, {
          gui_window = gui_window,
          pane = tab:active_pane(),
        })
      end
    end
  end

  return targets
end

local function ensure_fallback_window(workspace)
  for _, mux_window in ipairs(wezterm.mux.all_windows()) do
    if mux_window:get_workspace() ~= workspace then
      return
    end
  end

  local fallback_workspace = workspace == "default" and "__fallback__" or "default"
  wezterm.mux.spawn_window({
    workspace = fallback_workspace,
  })
end

local function destroy_workspace(workspace)
  ensure_fallback_window(workspace)

  for _, target in ipairs(workspace_tab_targets(workspace)) do
    if target.pane then
      target.gui_window:perform_action(act.CloseCurrentTab({ confirm = false }), target.pane)
      wezterm.sleep_ms(20)
    end
  end
end

local function confirm_delete_workspace(window, pane)
  local workspace = current_workspace(window)

  window:perform_action(
    act.InputSelector({
      title = "Delete Workspace",
      fuzzy = true,
      fuzzy_description = "Select DELETE if you are sure",
      choices = {
        {
          id = "__cancel__",
          label = confirm_choice_label("KEEP", "cancel", "#5c6d74"),
        },
        {
          id = "__delete__",
          label = confirm_choice_label("DELETE", workspace, "#b44d4d"),
        },
      },
      action = wezterm.action_callback(function(_, _, id)
        if id ~= "__delete__" then
          return
        end

        destroy_workspace(workspace)
      end),
    }),
    pane
  )
end

function M.setup(config)
  append_key(config, {
    key = "o",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      choose_workspace(window, pane)
    end),
  })

  append_key(config, {
    key = "n",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      prompt_new_workspace(window, pane)
    end),
  })

  append_key(config, {
    key = "r",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      prompt_rename_workspace(window, pane)
    end),
  })

  append_key(config, {
    key = "d",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      confirm_delete_workspace(window, pane)
    end),
  })
end

return M
