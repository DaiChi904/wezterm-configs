local M = {}

function M.get_active_ws_name(window)
  return window:active_workspace()
end

return M
