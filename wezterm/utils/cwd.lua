local M = {}

function M.get_cwd(pane)
  local cwd_uri = pane:get_current_working_dir()

  if not cwd_uri or cwd_uri.scheme ~= "file" then
    return nil
  end

  local path = cwd_uri.file_path
  return path ~= "" and path or nil
end

return M
