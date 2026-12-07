local M = {}

--- @return string[]
M.get_buf_lines = function()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  return lines
end


M.print_tables = function(table)
  for k, v in pairs(table) do
    if type(v) == "table" then
      print(k .. ":")
      M.print_tables(v)
    else
      print(k, v)
    end
  end
end

return M
