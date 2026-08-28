vim.pack.add({ "https://github.com/diogo464/hotreload.nvim" })

require("hotreload").setup({})

-- Auto-save when neovim loses focus
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  pattern = { "*" },
  command = "silent! wall",
})
