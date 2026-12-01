local M = {}

function M.setup()
  -- IDE-style diff colours: red deletions, green additions, yellow changes.
  -- Only backgrounds are set; text colour follows the theme. The hooks keep
  -- these overrides local to an open diffview, since highlights are global
  -- and plain vimdiff / fugitive diffs use them too.
  local saved = {}

  local backgrounds = {
    DiffviewDiffAddAsDelete = { bg = 0x5a2424, ctermbg = 52 },
    DiffAdd = { bg = 0x1e4a2e, ctermbg = 22 },
    DiffChange = { bg = 0x4a3f1a, ctermbg = 58 },
    DiffText = { bg = 0x6b5a20, ctermbg = 94 },
  }

  require("diffview").setup({
    enhanced_diff_hl = true,
    view = {
      merge_tool = {
        -- A and C side by side above, B below: keeps both conflict sides
        -- visible together while leaving the working copy full width.
        layout = "diff3_mixed",
      },
    },
    hooks = {
      view_opened = function()
        saved.fillchars_diff = vim.opt.fillchars:get().diff
        vim.opt.fillchars:append({ diff = "╱" })

        for name, hl in pairs(backgrounds) do
          saved[name] = vim.api.nvim_get_hl(0, { name = name })
          vim.api.nvim_set_hl(0, name, hl)
        end
      end,
      view_closed = function()
        if saved.fillchars_diff then
          vim.opt.fillchars:append({ diff = saved.fillchars_diff })
        else
          vim.opt.fillchars:remove("diff")
        end
        for name, hl in pairs(backgrounds) do
          if saved[name] then
            vim.api.nvim_set_hl(0, name, saved[name])
          end
        end
      end,
    },
  })
end

return M
