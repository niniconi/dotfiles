local M = {}

function M.setup()
  require("treesitter-context").setup({
    -- Match VS Code's sticky-scroll default: enough depth to show several
    -- nested scopes without pinning too much of the window.
    max_lines = 5,
  })
end

return M
