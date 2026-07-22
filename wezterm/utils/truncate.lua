local wezterm = require("wezterm")

local M = {}

local function normalized_width(width)
  return math.max(0, math.floor(width))
end

function M.path(text, width)
  width = normalized_width(width)

  if wezterm.column_width(text) <= width then
    return text
  end
  if width == 0 then
    return ""
  end

  local parts = {}
  for part in text:gmatch("[^/]+") do
    table.insert(parts, part)
  end

  local marker = "…/"
  local marker_width = wezterm.column_width(marker)
  if width <= marker_width then
    return wezterm.truncate_right(marker, width)
  end

  local suffix = ""
  for i = #parts, 1, -1 do
    local candidate = parts[i]
    if suffix ~= "" then
      candidate = candidate .. "/" .. suffix
    end

    if wezterm.column_width(marker .. candidate) > width then
      break
    end
    suffix = candidate
  end

  if suffix ~= "" then
    return marker .. suffix
  end

  local tail = wezterm.truncate_left(parts[#parts] or text, width - marker_width)
  return marker .. tail
end

function M.right(text, width, abbr)
  width = normalized_width(width)

  if wezterm.column_width(text) <= width then
    return text
  end
  if width == 0 then
    return ""
  end

  local abbr_width = wezterm.column_width(abbr)
  if abbr_width >= width then
    return wezterm.truncate_right(abbr, width)
  end

  return wezterm.truncate_right(text, width - abbr_width) .. abbr
end

return M
