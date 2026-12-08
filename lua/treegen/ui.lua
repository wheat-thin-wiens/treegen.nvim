local M = {}

---@class SelectItem
---@field all? boolean
---@field block? CodeBlock

---@param item SelectItem
---@param total integer
---@return string
local function format_item(item, total)
  if item.all then
    return string.format("All code blocks (%d)", total)
  end

  local b = item.block
  if not b then
    return "(unknown)"
  end

  local lang = b.lang ~= "" and ("[" .. b.lang .. "]") or "[plain]"
  local first = "(empty)"
  for _, line in ipairs(b.lines) do
    local trimmed = vim.trim(line)
    if trimmed ~= "" then
      first = trimmed
      break
    end
  end

  return string.format("Lines %d-%d %s — %s", b.start_line, b.end_line, lang, first)
end

---@class SelectOpts
---@field prompt_title? string
---@field preview_title? string
---@field prompt? string

---@param items SelectItem[]
---@param total integer
---@param get_preview fun(item: SelectItem): string[]
---@param on_choice fun(choice: SelectItem?)
---@param opts? SelectOpts
local function select_telescope(items, total, get_preview, on_choice, opts)
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local previewers = require("telescope.previewers")
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  pickers
    .new({}, {
      prompt_title = (opts and opts.prompt_title) or "Treegen: Select Code Block",
      finder = finders.new_table({
        results = items,
        entry_maker = function(item)
          local label = format_item(item, total)
          return {
            value = item,
            display = label,
            ordinal = label,
          }
        end,
      }),
      sorter = conf.generic_sorter({}),
      previewer = previewers.new_buffer_previewer({
        title = (opts and opts.preview_title) or "Tree Preview",
        define_preview = function(self, entry)
          local lines = get_preview(entry.value)
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
        end,
      }),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
          local selection = action_state.get_selected_entry()
          on_choice(selection and selection.value or nil)
        end)
        return true
      end,
    })
    :find()
end

---@param items SelectItem[]
---@param total integer
---@param get_preview fun(item: SelectItem): string[]
---@param on_choice fun(choice: SelectItem?)
---@param opts? SelectOpts
function M.select(items, total, get_preview, on_choice, opts)
  local ok = pcall(require, "telescope.pickers")
  if ok then
    select_telescope(items, total, get_preview, on_choice, opts)
    return
  end

  vim.ui.select(items, {
    prompt = (opts and opts.prompt) or "Select code block to convert to tree:",
    format_item = function(item)
      return format_item(item, total)
    end,
  }, on_choice)
end

return M
