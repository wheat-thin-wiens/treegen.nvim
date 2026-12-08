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

---@param block CodeBlock
---@return string[]?
local function strip_block(block)
  if #block.lines == 0 then
    return nil
  end

  local stripped, changed = render.strip(block.lines)
  if not changed then
    return nil
  end

  return stripped
end

---@param bufnr integer
---@param block CodeBlock
---@param transform fun(block: CodeBlock): string[]?
local function process_block(bufnr, block, transform)
  if not block.end_line then
    return
  end

  local updated = transform(block)
  if not updated then
    return
  end

  vim.api.nvim_buf_set_lines(bufnr, block.start_line, block.end_line - 1, false, updated)
end

---@param bufnr? integer
---@return integer?
local function validate_buf(bufnr)
  -- Resolve 0 to an explicit buffer ID before opening the picker,
  -- since pickers may temporarily change the current buffer.
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr

  if not vim.tbl_contains(config.settings.filetypes, vim.bo[bufnr].filetype) then
    vim.notify("Treegen does not support this filetype", vim.log.levels.WARN)
    return nil
  end

  return bufnr
end

---@param bufnr? integer
---@param opts { filter?: (fun(block: CodeBlock): boolean), empty_msg?: string, transform: (fun(block: CodeBlock): string[]?), select_opts?: SelectOpts }
local function select_and_apply(bufnr, opts)
  bufnr = validate_buf(bufnr)
  if not bufnr then
    return
  end

  local found = blocks.find_code_blocks(bufnr)
  if #found == 0 then
    vim.notify("No code blocks found in buffer", vim.log.levels.INFO)
    return
  end

  if opts.filter then
    found = vim.tbl_filter(opts.filter, found)
    if #found == 0 then
      vim.notify(opts.empty_msg or "No matching code blocks found in buffer", vim.log.levels.INFO)
      return
    end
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
        vim.list_extend(out, opts.transform(b) or { "(empty)" })
        table.insert(out, "")
      end
      return out
    end
    return (item.block and opts.transform(item.block)) or { "(empty)" }
  end, function(choice)
    if not choice or not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end

    if choice.all then
      for i = #found, 1, -1 do
        process_block(bufnr, found[i], opts.transform)
      end
    elseif choice.block then
      process_block(bufnr, choice.block, opts.transform)
    end
  end, opts.select_opts)
end

---@param bufnr? integer
---@param transform fun(block: CodeBlock): string[]?
---@param empty_msg string
local function apply_at_cursor(bufnr, transform, empty_msg)
  bufnr = validate_buf(bufnr)
  if not bufnr then
    return
  end

  local block = blocks.find_block_at_cursor(bufnr)
  if not block then
    vim.notify("No code block found at cursor", vim.log.levels.INFO)
    return
  end

  local updated = transform(block)
  if not updated then
    vim.notify(empty_msg, vim.log.levels.INFO)
    return
  end

  vim.api.nvim_buf_set_lines(bufnr, block.start_line, block.end_line - 1, false, updated)
end

---@param bufnr? integer
function M.generate_at_cursor(bufnr)
  apply_at_cursor(bufnr, render_block, "Code block is empty")
end

---@param bufnr? integer
function M.remove_at_cursor(bufnr)
  apply_at_cursor(bufnr, strip_block, "No tree diagram found in code block")
end

---@param bufnr? integer
function M.generate(bufnr)
  select_and_apply(bufnr, {
    transform = render_block,
  })
end

---@param bufnr? integer
function M.remove(bufnr)
  select_and_apply(bufnr, {
    filter = function(block)
      return render.has_tree(block.lines)
    end,
    empty_msg = "No tree diagrams found in buffer",
    transform = strip_block,
    select_opts = {
      prompt_title = "Treegen: Remove Tree from Code Block",
      preview_title = "Stripped Preview",
      prompt = "Select code block to remove tree from:",
    },
  })
end

return M
