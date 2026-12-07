local config = require("treegen.config")

local M = {}

function M.check()
  vim.health.start("treegen.nvim")

  -- 1. Neovim version
  if vim.fn.has("nvim-0.10") == 1 then
    vim.health.ok("Neovim >= 0.10")
  else
    vim.health.warn("Neovim < 0.10 detected; some features may not work as expected")
  end

  -- 2. Optional dependencies
  if pcall(require, "telescope.pickers") then
    vim.health.ok("telescope.nvim found (live tree previews enabled)")
  else
    vim.health.info("telescope.nvim not found; falling back to vim.ui.select (no live previews)")
  end

  -- 3. Configuration validation
  local settings = config.settings

  if type(settings.filetypes) == "table" and #settings.filetypes > 0 then
    local all_strings = true
    for _, ft in ipairs(settings.filetypes) do
      if type(ft) ~= "string" or ft == "" then
        all_strings = false
        break
      end
    end

    if all_strings then
      vim.health.ok("filetypes: " .. table.concat(settings.filetypes, ", "))
    else
      vim.health.error("filetypes must contain only non-empty strings")
    end
  else
    vim.health.error("filetypes must be a non-empty list of strings")
  end

  if
    type(settings.branch_length) == "number"
    and settings.branch_length >= 1
    and math.floor(settings.branch_length) == settings.branch_length
  then
    vim.health.ok("branch_length: " .. tostring(settings.branch_length))
  else
    vim.health.error("branch_length must be a positive integer")
  end

  if type(settings.ts_enabled) == "boolean" then
    vim.health.ok("ts_enabled: " .. tostring(settings.ts_enabled))
  else
    vim.health.error("ts_enabled must be a boolean")
  end
end

return M
