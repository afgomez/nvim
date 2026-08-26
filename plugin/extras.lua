vim.pack.add({
  "https://github.com/NMAC427/guess-indent.nvim",
  "https://github.com/vladdoster/remember.nvim",
  {
    src = "https://github.com/kylechui/nvim-surround",
    version = vim.version.range("4.x"), -- Use for stability; omit to use `main` branch for the latest features
  },
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/tpope/vim-rsi",
  "https://github.com/tpope/vim-unimpaired",
  "https://github.com/tpope/vim-repeat",
  "https://github.com/nvim-tree/nvim-web-devicons",

  -- These need tree-sitter to work
  "https://github.com/andymass/vim-matchup",
  "https://github.com/windwp/nvim-ts-autotag",
  "https://github.com/folke/ts-comments.nvim",
  "https://github.com/RRethy/nvim-treesitter-endwise",
})

require("guess-indent").setup({})

require("remember").setup({
  open_folds = true,
})

require("nvim-surround").setup({
  move_cursor = "sticky",
})
require("nvim-autopairs").setup({
  -- <CR> is mapped in lua/autocomplete.lua so it can confirm native completion first.
  map_cr = false,
})

-- matchup settings
vim.g.matchup_matchparen_deferred = 1
vim.g.matchup_matchparen_deferred_show_delay = 50
vim.g.matchup_matchparen_deferred_hide_delay = 300
vim.g.matchparent_offscreen = { method = "popup" }

require("nvim-ts-autotag").setup()

require("ts-comments").setup()
