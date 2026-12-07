local M = {}

---@class TreeNode
---@field text string
---@field children TreeNode[]

---@param lines TreeLine[]
---@return TreeNode[]
function M.build(lines)
  ---@type TreeNode[]
  local roots = {}
  ---@type { indent: integer, node: TreeNode }[]
  local stack = {}

  for _, item in ipairs(lines) do
    ---@type TreeNode
    local node = {
      text = item.text,
      children = {},
    }

    while #stack > 0 and stack[#stack].indent >= item.indent do
      table.remove(stack)
    end

    if #stack == 0 then
      table.insert(roots, node)
    else
      table.insert(stack[#stack].node.children, node)
    end

    table.insert(stack, { indent = item.indent, node = node })
  end

  return roots
end

return M
