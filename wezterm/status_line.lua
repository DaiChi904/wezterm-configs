local cwd_utils = require("utils.cwd")
local git = require("utils.git")
local nerdfonts = require("design.nerdfonts")
local palette = require("design.palette")
local tab_utils = require("utils.tab")
local truncate = require("utils.truncate")
local wezterm = require("wezterm")
local ws_utils = require("utils.ws")

local M = {}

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

local function build_left_status(window, pane)
  local cells = {}

  local cwd = cwd_utils.get_cwd(pane)
  local git_info = git.git_info(cwd)

  local dims = window:get_dimensions()
  local cwd_width = math.floor((dims.pixel_width / 100) * 25)
  local git_width = math.floor((dims.pixel_width / 100) * 20)

  local path_text = truncate.fp(cwd, cwd_width)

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
      nerdfonts.DEV_GIT_BRANCH .. " " .. truncate.right(git_text, git_width, "…")
    )
    push_separator(cells, "none", palette.status_bar.left.secondary, nerdfonts.PLE_UPPER_LEFT_TRIANGLE)
  else
    -- Filepath
    push_segment(
      cells,
      palette.status_bar.left.primary,
      palette.text.white,
      wezterm.nerdfonts.cod_folder_opened .. " " .. path_text
    )
    push_separator(cells, "none", palette.status_bar.left.primary, nerdfonts.PLE_UPPER_LEFT_TRIANGLE)
  end

  return wezterm.format(cells)
end

local function build_right_status(window)
  local cells = {}

  local workspace = ws_utils.get_active_ws_name(window)

  local current_tab_idx, current_tab_name = tab_utils.get_active_tab_info(window)
  local tab_amount = tab_utils.get_tab_amount(window)

  local dims = window:get_dimensions()
  local max_ws_name_width = math.floor((dims.pixel_width / 100) * 25)
  local max_tab_name_width = math.floor((dims.pixel_width / 100) * 20)

  -- Workspace
  push_separator(cells, "none", palette.status_bar.right.primary, nerdfonts.PLE_UPPER_RIGHT_TRIANGLE)
  push_segment(
    cells,
    palette.status_bar.right.primary,
    palette.text.white,
    "WS " .. truncate.right(workspace, max_ws_name_width, "…")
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
    string.format(
      "TAB (%d/%d) %s",
      current_tab_idx,
      tab_amount,
      truncate.right(current_tab_name, max_tab_name_width, "…")
    )
  )

  return wezterm.format(cells)
end

function M.setup(_config)
  wezterm.on("update-status", function(window, pane)
    window:set_left_status(build_left_status(window, pane))
    window:set_right_status(build_right_status(window))
  end)
end

return M
