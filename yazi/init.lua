-- git: show working-tree status as a linemode. Must precede other setups
-- that add linemodes so the status sign keeps its position.
require("git"):setup { order = 1500 }

-- sshfs: mount remote directories from within Yazi.
require("sshfs"):setup()

-- yafg: interactive ripgrep + fzf search.
require("yafg"):setup {
  editor = "nvim",
}
