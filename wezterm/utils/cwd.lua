local M = {}

function M.get_cwd(pane)
  local cwd_uri = pane:get_current_working_dir()

  assert(cwd_uri.scheme == "file")
  local fp = cwd_uri.file_path or "N/A"
  return fp
end

return M
