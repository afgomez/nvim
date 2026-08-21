vim.pack.add({
  "https://github.com/rebelot/kanagawa.nvim.git",
  { src = "https://github.com/catppuccin/nvim",  name = "catppuccin" },
  { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
})

vim.cmd("colorscheme catppuccin-nvim")
