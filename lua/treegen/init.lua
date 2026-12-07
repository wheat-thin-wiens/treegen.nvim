local blocks = require("treegen.blocks")
local config = require("treegen.config")
local tree = require("treegen.tree")
local render = require("treegen.render")
local ui = require("treegen.ui")

local M = {}

M.setup = config.setup

---@param block CodeBlock
---@return string[]?
local function render_block(block)
  local parsed = blocks.parse_block_lines(block)
  if #parsed == 0 then
    return nil
  end

  local roots = tree.build(parsed)
  return render.render(roots, { branch_length = config.settings.branch_length })
end

---@param bufnr integer
---@param block CodeBlock
local function process_block(bufnr, block)
  if not block.end_line then
    return
  end

  local rendered = render_block(block)
  if not rendered then
    return
  end

  vim.api.nvim_buf_set_lines(bufnr, block.start_line, block.end_line - 1, false, rendered)
end

---@param bufnr? integer
function M.generate(bufnr)
  -- Resolve 0 to an explicit buffer ID before opening the picker,
  -- since pickers may temporarily change the current buffer.
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr

  if not vim.tbl_contains(config.settings.filetypes, vim.bo[bufnr].filetype) then
    vim.notify("Treegen does not support this filetype", vim.log.levels.WARN)
    return
  end

  local found = blocks.find_code_blocks(bufnr)
  if #found == 0 then
    vim.notify("No code blocks found in buffer", vim.log.levels.INFO)
    return
  end

  ---@type SelectItem[]
  local items = {}
  if #found > 1 then
    table.insert(items, { all = true })
  end
  for _, block in ipairs(found) do
    table.insert(items, { block = block })
  end

  ui.select(items, #found, function(item)
    if item.all then
      local out = {}
      for _, b in ipairs(found) do
        table.insert(out, string.format("-- Lines %d-%d --", b.start_line, b.end_line))
        vim.list_extend(out, render_block(b) or { "(empty)" })
        table.insert(out, "")
      end
      return out
    end
    return (item.block and render_block(item.block)) or { "(empty)" }
  end, function(choice)
    if not choice or not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end

    if choice.all then
      for i = #found, 1, -1 do
        process_block(bufnr, found[i])
      end
    elseif choice.block then
      process_block(bufnr, choice.block)
    end
  end)
end

return M
