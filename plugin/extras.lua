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
})

require("guess-indent").setup({})

require("remember").setup({
  open_folds = true,
})

require("nvim-surround").setup({
  move_cursor = "sticky",
})

require("nvim-autopairs").setup({})
