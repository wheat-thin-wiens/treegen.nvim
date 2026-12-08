local treegen = require("treegen")

if vim.g.loaded_treegen then
  return
end

vim.g.loaded_treegen = true

local subcommands = {
  add = function(use_ui)
    if use_ui then
      treegen.generate(0)
    else
      treegen.generate_at_cursor(0)
    end
  end,
  remove = function(use_ui)
    if use_ui then
      treegen.remove(0)
    else
      treegen.remove_at_cursor(0)
    end
  end,
}

vim.api.nvim_create_user_command("Treegen", function(opts)
  local sub = opts.fargs[1]:lower()
  local mode = opts.fargs[2] and opts.fargs[2]:lower()
  local fn = subcommands[sub]

  if not fn or (mode and mode ~= "ui") or #opts.fargs > 2 then
    vim.notify("Usage: :Treegen <add|remove> [ui]", vim.log.levels.WARN)
    return
  end

  fn(mode == "ui")
end, {
  nargs = "+",
  complete = function(arg_lead, cmd_line)
    local args = vim.split(cmd_line, "%s+", { trimempty = true })
    local trailing_space = cmd_line:sub(-1) == " "

    -- First argument: subcommand
    if #args == 1 or (#args == 2 and not trailing_space) then
      return vim.tbl_filter(function(cmd)
        return vim.startswith(cmd, arg_lead:lower())
      end, vim.tbl_keys(subcommands))
    end

    -- Second argument: optional "ui"
    local sub = args[2] and args[2]:lower()
    if subcommands[sub] and (#args == 2 or (#args == 3 and not trailing_space)) then
      return vim.startswith("ui", arg_lead:lower()) and { "ui" } or {}
    end

    return {}
  end,
  desc = "Generate or remove tree structures in code blocks",
})

-- vim.api.nvim_create_user_command("Treegen Add", function()
--   treegen.generate(0)
-- end, { desc = "Generate tree diagrams in markdown code blocks" })
--
-- vim.api.nvim_create_user_command("Treegen Remove", function()
--   treegen.remove(0)
-- end, { desc = "Remove generated tree diagram from code blocks"})

-- vim.api.nvim_create_user_command("TreegenPrint", function()
--   treegen.print()
-- end, {})
