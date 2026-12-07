local chars = require("treegen.chars").chars

local M = {}

---@param nodes TreeNode[]
---@param prefix string
---@param branch string
---@param cont_vert string
---@param cont_empty string
---@param out string[]
local function render_children(nodes, prefix, branch, cont_vert, cont_empty, out)
  for i, node in ipairs(nodes) do
    local is_last = (i == #nodes)
    local corner = is_last and chars.corn_low_right or chars.vert_right
    table.insert(out, prefix .. corner .. branch .. " " .. node.text)

    if #node.children > 0 then
      local next_prefix = prefix .. (is_last and cont_empty or cont_vert)
      render_children(node.children, next_prefix, branch, cont_vert, cont_empty, out)
    end
  end
end

---@param roots TreeNode[]
---@param opts? { branch_length?: integer }
---@return string[]
function M.render(roots, opts)
  local branch_length = (opts and opts.branch_length) or 2
  local branch = string.rep(chars.hor, branch_length)
  local cont_vert = chars.vert .. string.rep(" ", branch_length + 1)
  local cont_empty = string.rep(" ", branch_length + 2)

  ---@type string[]
  local out = {}

  for _, root in ipairs(roots) do
    table.insert(out, root.text)
    if #root.children > 0 then
      render_children(root.children, "", branch, cont_vert, cont_empty, out)
    end
  end

  return out
end

return M
