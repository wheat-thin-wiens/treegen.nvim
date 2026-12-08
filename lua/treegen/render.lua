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

---@param str string
---@param pos integer
---@param prefix string
---@return boolean
local function starts_with(str, pos, prefix)
  return str:sub(pos, pos + #prefix - 1) == prefix
end

---@param line string
---@return string, boolean
local function strip_line(line)
  local pos = 1
  local len = #line
  local spaces = 0

  while pos <= len do
    if line:sub(pos, pos) == " " then
      pos = pos + 1
      spaces = spaces + 1
    elseif starts_with(line, pos, chars.vert) then
      pos = pos + #chars.vert
      spaces = spaces + 1
    else
      break
    end
  end

  local corner = nil
  if starts_with(line, pos, chars.vert_right) then
    corner = chars.vert_right
  elseif starts_with(line, pos, chars.corn_low_right) then
    corner = chars.corn_low_right
  elseif starts_with(line, pos, "└") then
    corner = "└"
  end

  if not corner then
    return line, false
  end

  pos = pos + #corner
  spaces = spaces + 1

  local hor_count = 0
  while starts_with(line, pos, chars.hor) do
    pos = pos + #chars.hor
    spaces = spaces + 1
    hor_count = hor_count + 1
  end

  if hor_count == 0 then
    return line, false
  end

  if pos <= len and line:sub(pos, pos) == " " then
    pos = pos + 1
    spaces = spaces + 1
  end

  return string.rep(" ", spaces) .. line:sub(pos), true
end

---@param lines string[]
---@return string[], boolean
function M.strip(lines)
  ---@type string[]
  local out = {}
  local changed = false

  for _, line in ipairs(lines) do
    local stripped, did_strip = strip_line(line)
    if did_strip then
      changed = true
    end
    table.insert(out, stripped)
  end

  return out, changed
end

---@param lines string[]
---@return boolean
function M.has_tree(lines)
  for _, line in ipairs(lines) do
    local _, did_strip = strip_line(line)
    if did_strip then
      return true
    end
  end
  return false
end

return M
