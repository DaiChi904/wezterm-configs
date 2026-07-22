local M = {}

local function find_active(tabs)
  for _, item in ipairs(tabs) do
    if item.is_active then
      return item
    end
  end
end

function M.get_active(window)
  local item = find_active(window:mux_window():tabs_with_info())
  return item and item.tab or nil
end

function M.get_display_title(tab)
  local title = tab:get_title()
  if title ~= "" then
    return title
  end

  local pane = tab:active_pane()
  return pane and pane:get_title() or ""
end

function M.get_active_tab_info(window)
  local tabs = window:mux_window():tabs_with_info()
  local item = find_active(tabs)
  if not item then
    return nil, nil, #tabs
  end

  -- WezTerm uses zero-based tab indexes; the status line displays one-based indexes.
  local index = item.index + 1
  local title = M.get_display_title(item.tab)

  return index, title, #tabs
end

return M
