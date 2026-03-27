local M = {}

function M.fp(text, width)
  if #text <= width then
    return text
  end

  local parts = {}
  for part in text:gmatch("[^/]+") do
    table.insert(parts, part)
  end

  local suffix = ""
  for i = #parts, 1, -1 do
    local candidate = parts[i]
    if suffix ~= "" then
      candidate = candidate .. "/" .. suffix
    end

    if #candidate + 2 > width then
      break
    end
    suffix = candidate
  end

  return suffix ~= "" and "…/" .. suffix or "…/…" .. (parts[#parts] or text):sub(-(width - 3))
end

function M.right(text, width, abbr)
  if #text <= width then
    return text
  end

  local max_width = width - #abbr

  local truncated = ""
  for i = 1, #text do
    local candidate = text:sub(1, i)

    if #candidate > max_width then
      break
    end
    truncated = candidate
  end

  return truncated .. abbr
end

return M
