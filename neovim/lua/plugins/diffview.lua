local M = {}

function M.setup()
  require("diffview").setup({
    view = {
      merge_tool = {
        -- A and C side by side above, B below: keeps both conflict sides
        -- visible together while leaving the working copy full width.
        layout = "diff3_mixed",
      },
    },
  })
end

return M
