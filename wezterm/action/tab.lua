local cwd_utils = require("utils.cwd")
local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

local function append_key(config, key)
  table.insert(config.keys, key)
end

local function safe_cwd(pane)
  local ok, cwd = pcall(cwd_utils.get_cwd, pane)
  if ok and cwd ~= "" then
    return cwd
  end
end

local function active_tab(window)
  for _, item in ipairs(window:mux_window():tabs_with_info()) do
    if item.is_active then
      return item.tab
    end
  end
end

local function tab_title(tab)
  local title = tab:get_title()
  if title == "" then
    title = tab:active_pane():get_title()
  end
  return title
end

local function tab_choice_label(index, total, title, is_active)
  local bg = is_active and "#ae8b2d" or "#5c6d74"
  return wezterm.format({
    { Background = { Color = bg } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = string.format(" (%d/%d) ", index, total) },
    { Background = { Color = "#3e3f46" } },
    { Foreground = { Color = "#FFFFFF" } },
    { Text = " " .. title .. " " },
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

local function choose_tab(window, pane)
  local tabs = window:mux_window():tabs_with_info()
  local total = #tabs
  local choices = {}

  for _, item in ipairs(tabs) do
    table.insert(choices, {
      id = tostring(item.tab:tab_id()),
      label = tab_choice_label(item.index + 1, total, tab_title(item.tab), item.is_active),
    })
  end

  window:perform_action(
    act.InputSelector({
      title = "Tabs",
      choices = choices,
      fuzzy = true,
      fuzzy_description = "Select a tab.",
      action = wezterm.action_callback(function(_, _, id)
        if not id then
          return
        end

        local tab = wezterm.mux.get_tab(tonumber(id))
        if tab then
          tab:activate()
        end
      end),
    }),
    pane
  )
end

local function prompt_new_tab(window, pane)
  window:perform_action(
    act.PromptInputLine({
      description = "New tab name",
      action = wezterm.action_callback(function(inner_window, inner_pane, line)
        if not line or line == "" then
          return
        end

        local tab = inner_window:mux_window():spawn_tab({
          cwd = safe_cwd(inner_pane),
        })
        tab:set_title(line)
        tab:activate()
      end),
    }),
    pane
  )
end

local function prompt_rename_tab(window, pane)
  local tab = active_tab(window)
  if not tab then
    return
  end

  window:perform_action(
    act.PromptInputLine({
      description = "Rename tab: " .. tab_title(tab),
      action = wezterm.action_callback(function(_, _, line)
        if line == nil then
          return
        end

        tab:set_title(line)
      end),
    }),
    pane
  )
end

local function confirm_delete_tab(window, pane)
  local tab = active_tab(window)
  if not tab then
    return
  end

  window:perform_action(
    act.InputSelector({
      title = "Delete Tab",
      fuzzy = true,
      fuzzy_description = "Select DELETE if you are sure",
      choices = {
        {
          id = "__cancel__",
          label = confirm_choice_label("KEEP", "cancel", "#5c6d74"),
        },
        {
          id = "__delete__",
          label = confirm_choice_label("DELETE", tab_title(tab), "#b44d4d"),
        },
      },
      action = wezterm.action_callback(function(inner_window, inner_pane, id)
        if id ~= "__delete__" then
          return
        end

        inner_window:perform_action(act.CloseCurrentTab({ confirm = false }), inner_pane)
      end),
    }),
    pane
  )
end

function M.setup(config)
  append_key(config, {
    key = "o",
    mods = "CMD|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      choose_tab(window, pane)
    end),
  })

  append_key(config, {
    key = "n",
    mods = "CMD|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      prompt_new_tab(window, pane)
    end),
  })

  append_key(config, {
    key = "r",
    mods = "CMD|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      prompt_rename_tab(window, pane)
    end),
  })

  append_key(config, {
    key = "d",
    mods = "CMD|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      confirm_delete_tab(window, pane)
    end),
  })

  append_key(config, {
    key = "w",
    mods = "CMD",
    action = wezterm.action_callback(function(window, pane)
      confirm_delete_tab(window, pane)
    end),
  })
end

return M
