local cwd_utils = require("utils.cwd")
local git = require("utils.git")
local nerdfonts = require("design.nerdfonts")
local palette = require("design.palette")
local tab_utils = require("utils.tab")
local truncate = require("utils.truncate")
local wezterm = require("wezterm")

local M = {}

local WIDTH_WEIGHTS = {
  path = 25,
  git = 20,
  workspace = 25,
  tab = 20,
}

local function push_segment(cells, bg, fg, text)
  table.insert(cells, { Background = { Color = bg } })
  table.insert(cells, { Foreground = { Color = fg } })
  table.insert(cells, { Text = " " .. text .. " " })
end

local function push_separator(cells, from_bg, to_bg, seg)
  table.insert(cells, { Background = { Color = from_bg } })
  table.insert(cells, { Foreground = { Color = to_bg } })
  table.insert(cells, { Text = seg })
end

local function segment_width(text)
  return wezterm.column_width(" " .. text .. " ")
end

local function status_widths(columns, has_git, tab_prefix)
  local fixed_width = segment_width(nerdfonts.COD_FOLDER_OPENED .. " ")
    + wezterm.column_width(nerdfonts.PLE_UPPER_LEFT_TRIANGLE)
    + wezterm.column_width(nerdfonts.PLE_UPPER_RIGHT_TRIANGLE)
    + segment_width("WS ")
    + wezterm.column_width(nerdfonts.PLE_UPPER_RIGHT_TRIANGLE)
    + segment_width(tab_prefix)

  local total_weight = WIDTH_WEIGHTS.path + WIDTH_WEIGHTS.workspace + WIDTH_WEIGHTS.tab
  if has_git then
    fixed_width = fixed_width
      + wezterm.column_width(nerdfonts.PLE_LOWER_RIGHT_TRIANGLE)
      + segment_width(nerdfonts.DEV_GIT_BRANCH .. " ")
    total_weight = total_weight + WIDTH_WEIGHTS.git
  end

  if fixed_width > columns then
    return nil
  end

  local available = columns - fixed_width
  return {
    path = math.floor(available * WIDTH_WEIGHTS.path / total_weight),
    git = has_git and math.floor(available * WIDTH_WEIGHTS.git / total_weight) or 0,
    workspace = math.floor(available * WIDTH_WEIGHTS.workspace / total_weight),
    tab = math.floor(available * WIDTH_WEIGHTS.tab / total_weight),
  }
end

local function build_left_status(cwd, git_info, widths)
  local cells = {}

  local path_text = truncate.path(cwd or "N/A", widths.path)

  if git_info then
    -- Filepath
    push_segment(
      cells,
      palette.status_bar.left.primary,
      palette.text.white,
      nerdfonts.COD_FOLDER_OPENED .. " " .. path_text
    )
    -- Git
    push_separator(
      cells,
      palette.status_bar.left.primary,
      palette.status_bar.left.secondary,
      nerdfonts.PLE_LOWER_RIGHT_TRIANGLE
    )
    local git_text = git_info.branch ~= "" and git_info.branch or git_info.repo
    if git_info.dirty then
      git_text = git_text .. " *"
    end
    push_segment(
      cells,
      palette.status_bar.left.secondary,
      palette.text.white,
      nerdfonts.DEV_GIT_BRANCH .. " " .. truncate.right(git_text, widths.git, "…")
    )
    push_separator(cells, "none", palette.status_bar.left.secondary, nerdfonts.PLE_UPPER_LEFT_TRIANGLE)
  else
    -- Filepath
    push_segment(
      cells,
      palette.status_bar.left.primary,
      palette.text.white,
      nerdfonts.COD_FOLDER_OPENED .. " " .. path_text
    )
    push_separator(cells, "none", palette.status_bar.left.primary, nerdfonts.PLE_UPPER_LEFT_TRIANGLE)
  end

  return wezterm.format(cells)
end

local function build_right_status(workspace, current_tab_name, tab_prefix, widths)
  local cells = {}

  -- Workspace
  push_separator(cells, "none", palette.status_bar.right.primary, nerdfonts.PLE_UPPER_RIGHT_TRIANGLE)
  push_segment(
    cells,
    palette.status_bar.right.primary,
    palette.text.white,
    "WS " .. truncate.right(workspace, widths.workspace, "…")
  )
  -- Tab
  push_separator(
    cells,
    palette.status_bar.right.primary,
    palette.status_bar.right.secondary,
    nerdfonts.PLE_UPPER_RIGHT_TRIANGLE
  )
  push_segment(
    cells,
    palette.status_bar.right.secondary,
    palette.text.white,
    tab_prefix .. truncate.right(current_tab_name, widths.tab, "…")
  )

  return wezterm.format(cells)
end

function M.setup(_config)
  wezterm.on("update-status", function(window, pane)
    local cwd = cwd_utils.get_cwd(pane)
    local git_info = git.git_info(cwd)
    local workspace = window:active_workspace()
    local current_tab_idx, current_tab_name, tab_amount = tab_utils.get_active_tab_info(window)
    current_tab_idx = current_tab_idx or 0
    current_tab_name = current_tab_name or "N/A"

    local tab_prefix = string.format("TAB (%d/%d) ", current_tab_idx, tab_amount)
    local columns = pane:tab():get_size().cols
    local widths = status_widths(columns, git_info ~= nil, tab_prefix)
    if not widths then
      window:set_left_status("")
      window:set_right_status("")
      return
    end

    window:set_left_status(build_left_status(cwd, git_info, widths))
    window:set_right_status(build_right_status(workspace, current_tab_name, tab_prefix, widths))
  end)
end

return M
