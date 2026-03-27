local M = {}

function M.get_active_tab_info(window)
  local tabs = window:mux_window():tabs_with_info()

  local active_tab = (function()
    for _, tab in ipairs(tabs) do
      if tab.is_active then
        return tab
      end
    end
  end)()

  -- Index defined in wezterm is zero-based. Meet　wezterm index style to lua's one.
  local idx = active_tab.index + 1
  local name = active_tab.tab:get_title()

  return idx, name
end

function M.get_tab_amount(window)
  local tabs = window:mux_window():tabs_with_info()
  return #tabs
end

return M
