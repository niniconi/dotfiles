-- Dump Neovim's *actually rendered* screen to a file for headless harnesses.
--
-- Why: terminal pane snapshots (herdr `pane read`, tmux capture-pane) miss
-- alternate-screen content. `screenstring()` reads the real grid instead, so
-- the dump includes line numbers, folds, indent guides and virtual text such
-- as git blame -- none of which exist in the raw buffer.
--
-- Usage (from any harness that can type into a Neovim pane):
--   :luafile <this-file>
--   cat /tmp/nvim-screen.txt
-- Set `vim.g.screen_dump_path` beforehand to override the output path.
--
-- This file is intentionally standalone: init.lua never sources it and it
-- defines no keymaps or autocmds.

local out_path = vim.g.screen_dump_path or "/tmp/nvim-screen.txt"

-- noice turns the cmdline into a floating window that would cover the buffer;
-- dismiss it so the dump shows the buffer rather than the :luafile command.
pcall(function()
  require("noice").cmd("dismiss")
end)
vim.cmd.redraw()

local width = vim.o.columns
local height = vim.o.lines - 1 -- last row is the cmdline/statusline
local lines = {}
for row = 1, height do
  local cells = {}
  for col = 1, width do
    cells[#cells + 1] = vim.fn.screenstring(row, col)
  end
  local text = table.concat(cells):gsub("%s+$", "")
  if text ~= "" then
    lines[#lines + 1] = string.format("%2d|%s", row, text)
  end
end
vim.fn.writefile(lines, out_path)
