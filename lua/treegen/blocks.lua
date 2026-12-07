local M = {}

---@class CodeBlock
---@field start_line integer 1-based line number of the opening fence
---@field end_line? integer 1-based line number of the closing fence
---@field lang string Language tag after the opening fence
---@field fence string Opening fence sequence (e.g. "```")
---@field lines string[] Lines inside the code block

---@class TreeLine
---@field indent integer Visual indent width before the first non-whitespace character
---@field text string Trimmed line content

---@param bufnr integer
---@return CodeBlock[]
function M.find_code_blocks(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  ---@type CodeBlock[]
  local blocks = {}
  ---@type CodeBlock?
  local current = nil

  for i, line in ipairs(lines) do
    local fence, lang = line:match("^%s*(```+)(.*)$")

    if fence then
      if not current then
        current = {
          start_line = i,
          lang = vim.trim(lang),
          fence = fence,
          lines = {},
        }
      elseif #fence >= #current.fence and vim.trim(lang) == "" then
        current.end_line = i
        table.insert(blocks, current)
        current = nil
      else
        table.insert(current.lines, line)
      end
    elseif current then
      table.insert(current.lines, line)
    end
  end

  return blocks
end

---@param bufnr integer
---@return CodeBlock?
function M.find_block_at_cursor(bufnr)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  for _, block in ipairs(M.find_code_blocks(bufnr)) do
    if block.end_line and row >= block.start_line and row <= block.end_line then
      return block
    end
  end
  return nil
end

---@param block CodeBlock
---@return TreeLine[]
function M.parse_block_lines(block)
  ---@type TreeLine[]
  local result = {}

  for _, line in ipairs(block.lines) do
    local ws, text = line:match("^(%s*)(.-)%s*$")
    if text ~= "" then
      table.insert(result, {
        indent = vim.fn.strdisplaywidth(ws),
        text = text,
      })
    end
  end

  return result
end

return M
