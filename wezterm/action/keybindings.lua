local default_act = require("action.default")
local resurrect_act = require("action.resurrect")
local tab_act = require("action.tab")
local workspace_act = require("action.workspace")

local M = {}

function M.setup(config)
  config.disable_default_key_bindings = true
  config.keys = {}

  default_act.setup(config)
  tab_act.setup(config)
  workspace_act.setup(config)
  resurrect_act.setup(config)
end

return M
