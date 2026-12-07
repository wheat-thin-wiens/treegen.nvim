local M = {}

--- @class TreegenSettings
--- @field settings settings

--- @class settings
--- @field filetypes string[]
--- @field ts_enabled boolean
--- @field branch_length integer

-- @type TreegenSettings
M.defaults = {
  filetypes = { "markdown" },
  ts_enabled = false,
  branch_length = 2,
}

M.settings = vim.deepcopy(M.defaults)

--- @param opts? TreegenSettings
M.setup = function(opts)
  M.settings = vim.tbl_deep_extend("force", M.defaults, opts or {})
end

return M
