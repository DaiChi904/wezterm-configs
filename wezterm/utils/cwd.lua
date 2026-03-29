local M = {}

function M.get_cwd(pane)
  if not pane then
    return nil
  end

  local ok, cwd_uri = pcall(function()
    return pane:get_current_working_dir()
  end)
  if not ok or not cwd_uri or cwd_uri.scheme ~= "file" then
    return nil
  end

  return cwd_uri.file_path
end

return M
