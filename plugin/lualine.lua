vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

require("lualine").setup({
  sections = {
    lualine_b = { "branch" },
    lualine_c = { "diagnostics", { "filename", path = 1 } },
    lualine_x = { "filetype" },
  },
  inactive_sections = {
    lualine_c = { { "filename", path = 1 } },
  },
})

vim.o.showmode = false
