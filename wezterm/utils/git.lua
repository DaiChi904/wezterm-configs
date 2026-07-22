local wezterm = require("wezterm")

local M = {}

local git_cache = {}

local function acquire_repo_root(cwd)
  local success, stdout, _ = wezterm.run_child_process({ "git", "-C", cwd, "rev-parse", "--show-toplevel" })
  return success and stdout:gsub("%s+$", "") or nil
end

local function acquire_current_git_branch(cwd)
  local dirty = false

  local success, stdout, _ = wezterm.run_child_process({ "git", "-C", cwd, "status", "--porcelain", "--branch" })
  if not success then
    return nil, dirty
  end

  local lines = wezterm.split_by_newlines(stdout)
  local branch = ""
  if lines[1] then
    branch = lines[1]:gsub("^##%s*", "")
    branch = branch:gsub("%.%.%..*$", "")
    branch = branch:gsub("%s+%[.*%]$", "")
  end

  for i = 2, #lines do
    local line = lines[i]
    if line and line ~= "" then
      dirty = true
      break
    end
  end

  return branch, dirty
end

local function acquire_head_commit_hash(cwd)
  local success, stdout, _ = wezterm.run_child_process({ "git", "-C", cwd, "rev-parse", "--short", "HEAD" })
  return success and stdout:gsub("%s+$", "") or "N/A"
end

function M.git_info(cwd)
  if not cwd or cwd == "" then
    return nil
  end

  local now = os.time()
  local cached = git_cache[cwd]
  if cached and now - cached.at < 2.5 then
    return cached.value
  end

  local repo_root = acquire_repo_root(cwd)
  if not repo_root then
    git_cache[cwd] = { at = now, value = nil }
    return nil
  end

  local branch, dirty = acquire_current_git_branch(cwd)
  if not branch then
    git_cache[cwd] = { at = now, value = nil }
    return nil
  end

  -- Return commit hash when no common branch exists
  if branch == "HEAD (no branch)" or branch == "HEAD" then
    branch = acquire_head_commit_hash(cwd)
  end

  local info = {
    root = repo_root,
    repo = repo_root:match("([^/]+)$") or repo_root,
    branch = branch,
    dirty = dirty,
  }

  git_cache[cwd] = { at = now, value = info }
  return info
end

return M
