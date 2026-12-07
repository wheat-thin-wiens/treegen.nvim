local treegen = require("treegen")

if vim.g.loaded_treegen then
  return
end

vim.g.loaded_treegen = true

vim.api.nvim_create_user_command("Treegen", function()
  treegen.generate(0)
end, { desc = "Generate tree diagrams in markdown code blocks" })

-- vim.api.nvim_create_user_command("TreegenPrint", function()
--   treegen.print()
-- end, {})
