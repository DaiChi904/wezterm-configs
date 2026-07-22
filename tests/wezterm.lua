local runtime = require("wezterm")

package.path = runtime.config_dir .. "/../wezterm/?.lua;" .. package.path

local failures = {}

local function fail(message)
  error(message, 2)
end

local function assert_equal(actual, expected, message)
  if actual ~= expected then
    fail(string.format("%s: expected %q, got %q", message, expected, actual))
  end
end

local function assert_width_at_most(text, width, message)
  local actual = runtime.column_width(text)
  if actual > width then
    fail(string.format("%s: expected width <= %d, got %d (%q)", message, width, actual, text))
  end
end

local function test(name, callback)
  local ok, err = pcall(callback)
  if not ok then
    table.insert(failures, name .. ": " .. tostring(err))
  end
end

test("cwd handles unavailable and remote directories", function()
  local cwd = require("utils.cwd")

  local ok, value = pcall(cwd.get_cwd, {
    get_current_working_dir = function()
      return nil
    end,
  })
  assert_equal(ok, true, "unknown cwd must not raise")
  assert_equal(value, nil, "unknown cwd")

  ok, value = pcall(cwd.get_cwd, {
    get_current_working_dir = function()
      return { scheme = "ssh", file_path = nil }
    end,
  })
  assert_equal(ok, true, "remote cwd must not raise")
  assert_equal(value, nil, "remote cwd")

  value = cwd.get_cwd({
    get_current_working_dir = function()
      return { scheme = "file", file_path = "/tmp/project" }
    end,
  })
  assert_equal(value, "/tmp/project", "local cwd")
end)

test("truncate respects terminal column widths", function()
  local truncate = require("utils.truncate")

  assert_equal(truncate.right("日本語", 5, "…"), "日本…", "wide-character truncation")
  assert_equal(truncate.right("abc", 0, "…"), "", "zero-width truncation")
  assert_equal(truncate.path("/a/b", 10), "/a/b", "short path")

  for width = 0, 12 do
    assert_width_at_most(truncate.right("日本語workspace", width, "…"), width, "bounded text")
    assert_width_at_most(truncate.path("/very/long/日本語", width), width, "bounded path")
  end
end)

test("active tab info has one source of truth", function()
  local tab = require("utils.tab")
  local mux_tab = {
    get_title = function()
      return ""
    end,
    active_pane = function()
      return {
        get_title = function()
          return "shell"
        end,
      }
    end,
  }
  local window = {
    mux_window = function()
      return {
        tabs_with_info = function()
          return {
            { index = 0, is_active = true, tab = mux_tab },
          }
        end,
      }
    end,
  }

  local index, title, total = tab.get_active_tab_info(window)
  assert_equal(index, 1, "tab index")
  assert_equal(title, "shell", "tab title fallback")
  assert_equal(total, 1, "tab count")
end)

test("status widths follow terminal columns", function()
  local handlers = {}
  local fake_wezterm = {
    add_to_config_reload_watch_list = function() end,
    column_width = runtime.column_width,
    nerdfonts = {
      cod_folder_opened = "F",
      dev_git_branch = "G",
      ple_lower_right_triangle = ">",
      ple_upper_left_triangle = "<",
      ple_upper_right_triangle = ">",
    },
    format = function(cells)
      local text = {}
      for _, cell in ipairs(cells) do
        if cell.Text then
          table.insert(text, cell.Text)
        end
      end
      return table.concat(text)
    end,
    on = function(name, callback)
      handlers[name] = callback
    end,
    run_child_process = function()
      return false, "", ""
    end,
    split_by_newlines = runtime.split_by_newlines,
  }

  package.loaded.wezterm = fake_wezterm
  package.loaded["design.nerdfonts"] = nil
  package.loaded["utils.git"] = nil
  package.loaded.status_line = nil

  local status_line = require("status_line")
  status_line.setup({})

  local left_status
  local right_status
  local terminal_columns = 40
  local tabs = {
    {
      index = 0,
      is_active = true,
      tab = {
        get_title = function()
          return "very-long-tab-name"
        end,
      },
    },
  }
  local window = {
    active_workspace = function()
      return "very-long-workspace-name"
    end,
    get_dimensions = function()
      return { pixel_width = 1200 }
    end,
    mux_window = function()
      return {
        tabs_with_info = function()
          return tabs
        end,
      }
    end,
    set_left_status = function(_, value)
      left_status = value
    end,
    set_right_status = function(_, value)
      right_status = value
    end,
  }
  local pane = {
    get_current_working_dir = function()
      return { scheme = "file", file_path = "/very/long/path/to/project" }
    end,
    get_dimensions = function()
      return { cols = 40 }
    end,
    tab = function()
      return {
        get_size = function()
          return { cols = terminal_columns }
        end,
      }
    end,
  }

  handlers["update-status"](window, pane)
  package.loaded.wezterm = runtime

  if not left_status:find("…", 1, true) then
    fail("left status was not truncated to terminal columns: " .. left_status)
  end
  if not right_status:find("…", 1, true) then
    fail("right status was not truncated to terminal columns: " .. right_status)
  end

  local status_width = runtime.column_width(left_status .. right_status)
  if status_width > terminal_columns then
    fail(string.format("combined status width exceeds terminal: %d > %d", status_width, terminal_columns))
  end

  terminal_columns = 10
  handlers["update-status"](window, pane)
  if left_status ~= "" or right_status ~= "" then
    fail("status must be hidden when fixed labels cannot fit")
  end
end)

package.loaded.wezterm = runtime

if #failures > 0 then
  for _, failure in ipairs(failures) do
    print("TEST FAILURE: " .. failure)
  end
  error(table.concat(failures, "\n"), 0)
end

return {
  disable_default_key_bindings = true,
  keys = {
    {
      key = "F24",
      mods = "NONE",
      action = runtime.action.EmitEvent("__tests_passed__"),
    },
  },
}
